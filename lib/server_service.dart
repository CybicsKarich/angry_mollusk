import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';

class ServerConfigData {
  final bool maintenance;
  final String maintenanceText;
  final List<String> bannedIds;
  final Map<String, String> banReasons;
  final Map<String, int> promoMoney;
  final Map<String, String> promoCases;
  final Map<String, String> promoLuck;

  const ServerConfigData({
    this.maintenance = false,
    this.maintenanceText = 'Идут технические работы. Скоро вернёмся!',
    this.bannedIds = const [],
    this.banReasons = const {},
    this.promoMoney = const {},
    this.promoCases = const {},
    this.promoLuck = const {},
  });

  factory ServerConfigData.fromJson(Map<String, dynamic> json) {
    final rawBanned = (json['banned_ids'] as List<dynamic>?) ?? [];
    final rawReasons = (json['ban_reasons'] as Map<String, dynamic>?) ?? {};
    final rawMoney = (json['promo_money'] as Map<String, dynamic>?) ?? {};
    final rawCases = (json['promo_cases'] as Map<String, dynamic>?) ?? {};
    final rawLuck = (json['promo_luck'] as Map<String, dynamic>?) ?? {};

    return ServerConfigData(
      maintenance: json['maintenance'] as bool? ?? false,
      maintenanceText: json['maintenance_text'] as String? ?? 'Идут технические работы. Скоро вернёмся!',
      bannedIds: rawBanned.map((e) => e.toString().trim()).toList(),
      banReasons: rawReasons.map((k, v) => MapEntry(k.toString().trim(), v.toString())),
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
  static String playerId = '000000';
  static bool isConnected = false;

  static Future<String> getOrCreatePlayerId() async {
    final prefs = await SharedPreferences.getInstance();
    String? saved = prefs.getString('karrick_player_id');
    if (saved == null || saved.length != 6) {
      final rnd = Random.secure();
      saved = (100000 + rnd.nextInt(900000)).toString();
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

  static bool get isCurrentPlayerBanned => currentConfig.bannedIds.contains(playerId);

  static String get currentBanReason =>
      currentConfig.banReasons[playerId] ?? 'Аккаунт заблокирован администратором Karrick Studio.';
}
