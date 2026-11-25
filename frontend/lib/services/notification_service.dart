import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'api_client.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const int _exerciseReminderId = 1001;
  static const int _quitReminderId = 1002;
  static const int _rankingAlertId = 1003;
  static const int _testNotificationId = 1099;

  static const String _channelId = 'smokeout_reminders';
  static const String _channelName = 'Smoke Out 알림';
  static const String _channelDesc = '운동, 금연, 주간 랭킹 알림을 보냅니다.';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> init() async {
    if (kIsWeb || _initialized) return;

    try {
      tzdata.initializeTimeZones();

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );

      await _plugin.initialize(
        settings: const InitializationSettings(
          android: androidInit,
          iOS: darwinInit,
          macOS: darwinInit,
        ),
      );

      if (Platform.isAndroid) {
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        await androidPlugin?.createNotificationChannel(
          const AndroidNotificationChannel(
            _channelId,
            _channelName,
            description: _channelDesc,
            importance: Importance.high,
          ),
        );
      }

      _initialized = true;
    } catch (e) {
      debugPrint('NotificationService init error: $e');
    }
  }

  Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    await init();

    try {
      if (Platform.isAndroid) {
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        final granted = await androidPlugin?.requestNotificationsPermission();
        return granted ?? false;
      }
      if (Platform.isIOS) {
        final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        final granted = await iosPlugin?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
    } catch (e) {
      debugPrint('Notification permission request error: $e');
    }
    return false;
  }

  NotificationDetails _details() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBanner: true,
        presentList: true,
        presentSound: true,
      ),
    );
  }

  tz.TZDateTime _nextDailyTime(int hour, int minute) {
    final now = DateTime.now();
    var target = DateTime(now.year, now.month, now.day, hour, minute);
    if (!target.isAfter(now)) {
      target = target.add(const Duration(days: 1));
    }
    return tz.TZDateTime.from(target, tz.UTC);
  }

  tz.TZDateTime _nextWeeklyTime(int weekday, int hour, int minute) {
    final now = DateTime.now();
    var target = DateTime(now.year, now.month, now.day, hour, minute);
    while (target.weekday != weekday || !target.isAfter(now)) {
      target = target.add(const Duration(days: 1));
    }
    return tz.TZDateTime.from(target, tz.UTC);
  }

  Future<void> syncFromSettings(
    NotificationSettingsData settings, {
    bool requestPermissionIfNeeded = false,
  }) async {
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) return;
    await init();

    final anyEnabled = settings.exerciseReminder ||
        settings.quitReminder ||
        settings.rankingAlert;

    if (anyEnabled && requestPermissionIfNeeded) {
      await requestPermission();
    }

    try {
      if (settings.exerciseReminder) {
        await _plugin.zonedSchedule(
          id: _exerciseReminderId,
          title: '오늘의 운동 시간이에요!',
          body: '가벼운 스트레칭이나 걷기로 흡연 욕구를 이겨내 보세요.',
          scheduledDate: _nextDailyTime(19, 0),
          notificationDetails: _details(),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      } else {
        await _plugin.cancel(id: _exerciseReminderId);
      }

      if (settings.quitReminder) {
        await _plugin.zonedSchedule(
          id: _quitReminderId,
          title: '오늘도 금연을 응원해요!',
          body: '담배 대신 나를 위한 건강한 선택을 이어가고 있어요.',
          scheduledDate: _nextDailyTime(9, 0),
          notificationDetails: _details(),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      } else {
        await _plugin.cancel(id: _quitReminderId);
      }

      if (settings.rankingAlert) {
        await _plugin.zonedSchedule(
          id: _rankingAlertId,
          title: '주간 랭킹이 업데이트되었어요!',
          body: '이번 주 내 순위와 포인트를 확인해 보세요.',
          scheduledDate: _nextWeeklyTime(DateTime.monday, 9, 0),
          notificationDetails: _details(),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        );
      } else {
        await _plugin.cancel(id: _rankingAlertId);
      }
    } catch (e) {
      debugPrint('Notification schedule sync error: $e');
    }
  }

  Future<bool> showTestNotification() async {
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) return false;
    final granted = await requestPermission();
    if (!granted) {
      return false;
    }

    await _plugin.show(
      id: _testNotificationId,
      title: 'Smoke Out 알림 테스트',
      body: '알림이 정상적으로 작동하고 있어요!',
      notificationDetails: _details(),
    );
    return true;
  }
}
