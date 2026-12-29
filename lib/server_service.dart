import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'notification_service.dart';

class PlayerGiftData {
  final String giftId;
  final double amount;
  final String message;

  const PlayerGiftData({
    required this.giftId,
    required this.amount,
    required this.message,
  });
}

class ServerConfigData {
  final bool maintenance;
  final String maintenanceText;
  final String announcement;
  final List<String> bannedIds;
  final Map<String, String> banReasons;
  final Map<String, PlayerGiftData> gifts;
  final Map<String, int> promoMoney;
  final Map<String, String> promoCases;
  final Map<String, String> promoLuck;

  const ServerConfigData({
    this.maintenance = false,
    this.maintenanceText = 'Идут технические работы. Скоро вернёмся!',
    this.announcement = '',
    this.bannedIds = const [],
    this.banReasons = const {},
    this.gifts = const {},
    this.promoMoney = const {},
    this.promoCases = const {},
    this.promoLuck = const {},
  });

  factory ServerConfigData.fromJson(Map<String, dynamic> json) {
    final rawBanned = (json['banned_ids'] as List<dynamic>?) ?? [];
    final rawReasons = (json['ban_reasons'] as Map<String, dynamic>?) ?? {};
    final rawGifts = (json['gifts'] as Map<String, dynamic>?) ?? {};
    final rawMoney = (json['promo_money'] as Map<String, dynamic>?) ?? {};
    final rawCases = (json['promo_cases'] as Map<String, dynamic>?) ?? {};
    final rawLuck = (json['promo_luck'] as Map<String, dynamic>?) ?? {};

    final parsedGifts = <String, PlayerGiftData>{};
    rawGifts.forEach((k, v) {
      final key = k.toString().trim();
      if (v is Map<String, dynamic>) {
        final gId = (v['id'] ?? 'default_gift').toString().trim();
        final amt = (v['amount'] as num?)?.toDouble() ?? 0.0;
        final msg = (v['text'] ?? 'Подарок от разработчика!').toString();
        if (amt > 0) {
          parsedGifts[key] = PlayerGiftData(giftId: gId, amount: amt, message: msg);
        }
      } else if (v is num && v > 0) {
        parsedGifts[key] = PlayerGiftData(
          giftId: 'gift_${v.toInt()}',
          amount: v.toDouble(),
          message: 'Подарок от Karrick Studio!',
        );
      }
    });

    return ServerConfigData(
      maintenance: json['maintenance'] as bool? ?? false,
      maintenanceText: json['maintenance_text'] as String? ?? 'Идут технические работы. Скоро вернёмся!',
      announcement: (json['announcement'] as String? ?? '').trim(),
      bannedIds: rawBanned.map((e) => e.toString().trim()).toList(),
      banReasons: rawReasons.map((k, v) => MapEntry(k.toString().trim(), v.toString())),
      gifts: parsedGifts,
      promoMoney: rawMoney.map((k, v) => MapEntry(k.toString().trim().toUpperCase(), (v as num).toInt())),
      promoCases: rawCases.map((k, v) => MapEntry(k.toString().trim().toUpperCase(), v.toString().trim().toLowerCase())),
      promoLuck: rawLuck.map((k, v) => MapEntry(k.toString().trim().toUpperCase(), v.toString())),
    );
  }

  Map<String, dynamic> toPromoJson() => {
        'money': promoMoney,
        'cases': promoCases,
        'luck': promoLuck,
      };
}

class ServerService { 
  static const String fullGistUrl = 
    'https://gist.' 
    'githubusercontent.com' 
    '/CybicsKarich/de0c3818f6fa974242538ed4a53aeef0' 
    '/raw/karrick_server.json';

  static ServerConfigData currentConfig = const ServerConfigData();
  static String playerId = '00000000';
  static bool isConnected = false;

  // Генерируем уникальный 8-значный ID игрока (10000000 - 99999999)
  static Future<String> getOrCreatePlayerId() async {
    final prefs = await SharedPreferences.getInstance();
    String? saved = prefs.getString('karrick_player_id');
    if (saved == null || saved.length != 8) {
      final rnd = Random.secure();
      saved = (10000000 + rnd.nextInt(90000000)).toString();
      await prefs.setString('karrick_player_id', saved);
    }
    playerId = saved;
    return saved;
  }

  static Future<ServerConfigData> fetchServerConfig() async {
    await getOrCreatePlayerId();
    final prefs = await SharedPreferences.getInstance();

    HttpClient? client;
    try {
      client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
      final uri = Uri.parse('$fullGistUrl?t=${DateTime.now().millisecondsSinceEpoch}');
      final req = await client.getUrl(uri);
      req.headers.set(HttpHeaders.userAgentHeader, 'AngryMolluskClient/1.0');
      req.headers.set(HttpHeaders.cacheControlHeader, 'no-cache, no-store, must-revalidate');
      final resp = await req.close().timeout(const Duration(seconds: 6));

      if (resp.statusCode == 200) {
        final body = await resp.transform(utf8.decoder).join();
        final decoded = jsonDecode(body) as Map<String, dynamic>;
        currentConfig = ServerConfigData.fromJson(decoded);
        isConnected = true;
        await prefs.setString('karrick_cached_server_json', body);
        if (decoded['push'] is Map<String, dynamic>) {
          final push = decoded['push'] as Map<String, dynamic>;
          await NotificationService.showCustomServerPush(
            pushId: (push['id'] ?? '').toString(),
            title: (push['title'] ?? 'Angry Mollusk').toString(),
            body: (push['body'] ?? '').toString(),
          );
        }
        return currentConfig;
      }
    } catch (e) {
      isConnected = false;
      final cachedBody = prefs.getString('karrick_cached_server_json');
      if (cachedBody != null) {
        try {
          currentConfig = ServerConfigData.fromJson(jsonDecode(cachedBody) as Map<String, dynamic>);
        } catch (_) {}
      }
    } finally {
      client?.close(force: true);
    }

    return currentConfig;
  }

  // Проверяем, есть ли новое объявление для всех игроков (показывается 1 раз для каждого нового текста)
  static Future<String?> checkPendingAnnouncement() async {
    final text = currentConfig.announcement;
    if (text.isEmpty) return null;
    final prefs = await SharedPreferences.getInstance();
    final lastSeen = prefs.getString('karrick_last_seen_announcement') ?? '';
    if (lastSeen == text) return null;
    await prefs.setString('karrick_last_seen_announcement', text);
    return text;
  }

  // Проверяем и автоматически зачисляем личный подарок по ID игрока
  static Future<PlayerGiftData?> claimPendingGiftIfAny() async {
    final gift = currentConfig.gifts[playerId];
    if (gift == null || gift.amount <= 0) return null;

    final prefs = await SharedPreferences.getInstance();
    final claimedIds = prefs.getStringList('karrick_claimed_gift_ids') ?? [];
    final uniqueKey = '${playerId}_${gift.giftId}';
    if (claimedIds.contains(uniqueKey)) return null;

    final currentBal = prefs.getDouble('ivandrop_shared_balance') ?? 10.0;
    final newBal = double.parse((currentBal + gift.amount).toStringAsFixed(2));
    await prefs.setDouble('ivandrop_shared_balance', newBal);

    claimedIds.add(uniqueKey);
    await prefs.setStringList('karrick_claimed_gift_ids', claimedIds);
    return gift;
  }

  static bool get isCurrentPlayerBanned => currentConfig.bannedIds.contains(playerId);

  static String get currentBanReason =>
      currentConfig.banReasons[playerId] ?? 'Аккаунт заблокирован администратором Karrick Studio.';

    static const MethodChannel _clockChannel = MethodChannel('angry_mollusk/clock');
  static int _trustedOffsetMs = 0;

  static int get trustedNowMs => DateTime.now().millisecondsSinceEpoch + _trustedOffsetMs;

  // Синхронизируем честное время по аппаратному счётчику Android + серверу (если есть сеть)
  static Future<int> syncMonotonicTime() async {
    final prefs = await SharedPreferences.getInstance();
    final deviceNow = DateTime.now().millisecondsSinceEpoch;
    final savedReal = prefs.getInt('karrick_mono_real_ms') ?? 0;
    final savedElapsed = prefs.getInt('karrick_mono_elapsed_ms') ?? -1;

    int? elapsedNow;
    try {
      elapsedNow = await _clockChannel.invokeMethod<int>('elapsedRealtime');
    } catch (_) {}

    // 1. Если есть интернет и сервер ответил — берём эталон с сервера и привязываем к elapsedRealtime
    if (isConnected) {
      // Перепроверяем точное серверное время по HTTP Date
      final serverMs = await _fetchQuickServerMs();
      if (serverMs != null) {
        _trustedOffsetMs = serverMs - deviceNow;
        await prefs.setInt('karrick_mono_real_ms', serverMs);
        if (elapsedNow != null) {
          await prefs.setInt('karrick_mono_elapsed_ms', elapsedNow);
        }
        return serverMs;
      }
    }

    // 2. Офлайн-режим: считаем реальное время по аппаратному таймеру процессора (перемотка часов бессильна!)
    if (elapsedNow != null && savedReal > 0 && savedElapsed >= 0 && elapsedNow >= savedElapsed) {
      final realPassed = elapsedNow - savedElapsed;
      final trueNow = savedReal + realPassed;
      _trustedOffsetMs = trueNow - deviceNow;
      await prefs.setInt('karrick_mono_real_ms', trueNow);
      await prefs.setInt('karrick_mono_elapsed_ms', elapsedNow);
      return trueNow;
    }

        // 3. Если телефон перезагружали без сети (elapsedNow < savedElapsed):
    // Не доверяем системным часам телефона — замораживаем время на savedReal до подключения к сети!
    if (savedReal > 0) {
      _trustedOffsetMs = savedReal - deviceNow;
      if (elapsedNow != null) {
        await prefs.setInt('karrick_mono_elapsed_ms', elapsedNow);
      }
      return savedReal;
    }

    _trustedOffsetMs = 0;
    await prefs.setInt('karrick_mono_real_ms', deviceNow);
    if (elapsedNow != null) {
      await prefs.setInt('karrick_mono_elapsed_ms', elapsedNow);
    }
    return deviceNow;
  }

  static Future<int?> _fetchQuickServerMs() async {
    HttpClient? client;
    try {
      client = HttpClient()..connectionTimeout = const Duration(seconds: 3);
      final req = await client.headUrl(Uri.parse('https://google.com'));
      final resp = await req.close().timeout(const Duration(seconds: 3));
      await resp.drain();
      final dateStr = resp.headers.value(HttpHeaders.dateHeader);
      if (dateStr != null) {
        return HttpDate.parse(dateStr).millisecondsSinceEpoch;
      }
    } catch (_) {
    } finally {
      client?.close(force: true);
    }
    return null;
  }
    // Мгновенное чтение честного времени по аппаратному счётчику Android (без сетевой задержки)
  static Future<int> getFastMonotonicNowMs() async {
    final prefs = await SharedPreferences.getInstance();
    final deviceNow = DateTime.now().millisecondsSinceEpoch;
    final savedReal = prefs.getInt('karrick_mono_real_ms') ?? 0;
    final savedElapsed = prefs.getInt('karrick_mono_elapsed_ms') ?? -1;

    int? elapsedNow;
    try {
      elapsedNow = await _clockChannel.invokeMethod<int>('elapsedRealtime');
    } catch (_) {}

    if (elapsedNow != null && savedReal > 0 && savedElapsed >= 0 && elapsedNow >= savedElapsed) {
      final trueNow = savedReal + (elapsedNow - savedElapsed);
      _trustedOffsetMs = trueNow - deviceNow;
      return trueNow;
    }

    return syncMonotonicTime();
  }
}

