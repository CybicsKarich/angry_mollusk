import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  // ID уведомлений
  static const int idPlantMature = 101;
  static const int idMolluskHungry = 102;
  static const int idDailyCase = 201;
  static const int idPass5Case = 202;
  static const int idPass15Case = 203;
  static const int idCustomServer = 301;

  static Future<void> init() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Moscow'));

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _plugin.initialize(initSettings);

    final androidImpl = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.requestNotificationsPermission();

    _initialized = true;
  }

  static Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('karrick_notifications_enabled') ?? true;
  }

  static Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('karrick_notifications_enabled', enabled);
    if (!enabled) {
      await _plugin.cancelAll();
    }
  }

  static Future<void> _scheduleSafe({
    required int notifId,
    required String title,
    required String body,
    required tz.TZDateTime scheduled,
    required NotificationDetails details,
  }) async {
    try {
      await _plugin.zonedSchedule(
        notifId,
        title,
        body,
        scheduled,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {
      try {
        await _plugin.zonedSchedule(
          notifId,
          title,
          body,
          scheduled,
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        );
      } catch (_) {}
    }
  }

  // =========================================================================
  // ТИП 1: ОГОРОД МОЛЛЮСКА («Растение созрело» и «Дон Моллюск проголодался»)
  // =========================================================================
  static Future<void> schedulePlantMatureAt(int targetEpochMs) async {
    if (!await isEnabled()) return;
    await init();
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final delayMs = targetEpochMs - nowMs;
    if (delayMs <= 5000) return;

    final scheduled = tz.TZDateTime.now(tz.local).add(Duration(milliseconds: delayMs));
    await _scheduleSafe(
      notifId: idPlantMature,
      title: 'Огород Моллюска',
      body: 'Растение созрело',
      scheduled: scheduled,
      details: const NotificationDetails(
        android: AndroidNotificationDetails(
          'garden_channel',
          'Огород Моллюска',
          channelDescription: 'Уведомления о созревании растений и голоде Моллюска',
          importance: Importance.high,
          priority: Priority.high,
          color: Color(0xFF2E7D32),
        ),
      ),
    );
  }

 static Future<void> cancelPlantMature() async {
    await init();
    await _plugin.cancel(idPlantMature);
  }

  static Future<void> scheduleMolluskHungryNextDay() async {
    if (!await isEnabled()) return;
    await init();

    final nowMsk = tz.TZDateTime.now(tz.getLocation('Europe/Moscow'));
    final nextMorning = tz.TZDateTime(
      tz.getLocation('Europe/Moscow'),
      nowMsk.year,
      nowMsk.month,
      nowMsk.day + 1,
      0,
      1,
    );

    await _scheduleSafe(
      notifId: idMolluskHungry,
      title: 'Огород Моллюска',
      body: 'Дон Моллюск проголодался',
      scheduled: nextMorning,
      details: const NotificationDetails(
        android: AndroidNotificationDetails(
          'garden_channel',
          'Огород Моллюска',
          channelDescription: 'Уведомления о созревании растений и голоде Моллюска',
          importance: Importance.high,
          priority: Priority.high,
          color: Color(0xFF2E7D32),
        ),
      ),
    );
  }

  // =========================================================================
  // ТИП 2: БЕСПЛАТНЫЙ КЕЙС В IVANDROP ОТКРЫЛСЯ
  // =========================================================================
  static Future<void> scheduleFreeCaseOpened({
    required int notifId,
    required Duration delay,
    required String caseName,
  }) async {
    if (!await isEnabled()) return;
    await init();
    if (delay.inSeconds <= 5) return;

    final scheduled = tz.TZDateTime.now(tz.local).add(delay);
    await _scheduleSafe(
      notifId: notifId,
      title: 'IvanDrop ($caseName)',
      body: 'Бесплатный кейс в IvanDrop открылся',
      scheduled: scheduled,
      details: const NotificationDetails(
        android: AndroidNotificationDetails(
          'ivandrop_channel',
          'Бесплатные кейсы IvanDrop',
          channelDescription: 'Уведомления о готовности бесплатных кейсов в IvanDrop',
          importance: Importance.high,
          priority: Priority.high,
          color: Color(0xFFFF8C00),
        ),
      ),
    );
  }

  // =========================================================================
  // ТИП 3: ТВОЙ СОБСТВЕННЫЙ ТЕКСТ С СЕРВЕРА (GITHUB GIST)
  // =========================================================================
  static Future<void> showCustomServerPush({
    required String pushId,
    required String title,
    required String body,
  }) async {
    if (body.trim().isEmpty) return;
    if (!await isEnabled()) return;

    final prefs = await SharedPreferences.getInstance();
    final lastPushId = prefs.getString('karrick_last_shown_push_id') ?? '';
    if (lastPushId == pushId) return;

    await init();
    await prefs.setString('karrick_last_shown_push_id', pushId);

    await _plugin.show(
      idCustomServer,
      title.trim().isEmpty ? 'Angry Mollusk' : title.trim(),
      body.trim(),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'news_channel',
          'Новости от разработчика',
          channelDescription: 'Специальные уведомления от Karrick Studio',
          importance: Importance.max,
          priority: Priority.max,
          color: Color(0xFFFFD54F),
        ),
      ),
    );
  }
}

