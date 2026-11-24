import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show ChangeNotifier, debugPrint, kIsWeb;
import 'package:health/health.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';

class HealthSyncService extends ChangeNotifier {
  HealthSyncService._();
  static final HealthSyncService instance = HealthSyncService._();

  static const _prefDateKey = 'smokeout_steps_date';
  static const _prefTodayStepsKey = 'smokeout_steps_today';
  static const _prefTodayCaloriesKey = 'smokeout_calories_today';
  static const _prefLastRawKey = 'smokeout_steps_last_raw';

  final Health _health = Health();
  StreamSubscription<StepCount>? _pedometerSub;
  Timer? _debounceTimer;

  int _liveSteps = 0;
  int _liveCalories = 0;
  int _lastSyncedSteps = -1;
  int _lastSyncedCalories = -1;
  bool _started = false;
  bool _isSyncingApi = false;
  bool _isSyncingBackend = false;

  int get liveSteps => _liveSteps;
  int get liveCalories => _liveCalories;

  String _todayKey([DateTime? dt]) {
    final now = dt ?? DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  /// Bắt đầu đếm bước chân thời gian thực (cảm biến Pedometer) + đồng bộ Health API (iOS/Android/Samsung).
  Future<void> startRealtimeTracking() async {
    if (kIsWeb || (!Platform.isIOS && !Platform.isAndroid)) return;

    await _loadCachedTodaySteps();

    if (!_started) {
      _started = true;
      await _startPedometerStream();
    }

    await syncTodaySteps(requestPermission: true);
  }

  Future<void> _loadCachedTodaySteps() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedDate = prefs.getString(_prefDateKey);
      final today = _todayKey();
      if (savedDate == today) {
        final cachedSteps = prefs.getInt(_prefTodayStepsKey) ?? 0;
        final cachedCalories = prefs.getInt(_prefTodayCaloriesKey) ?? 0;
        bool changed = false;
        if (cachedSteps > _liveSteps) {
          _liveSteps = cachedSteps;
          changed = true;
        }
        if (cachedCalories > _liveCalories) {
          _liveCalories = cachedCalories;
          changed = true;
        }
        if (changed) notifyListeners();
      } else {
        await prefs.setString(_prefDateKey, today);
        await prefs.setInt(_prefTodayStepsKey, 0);
        await prefs.setInt(_prefTodayCaloriesKey, 0);
        await prefs.remove(_prefLastRawKey);
      }
    } catch (e) {
      debugPrint('HealthSyncService cache error: $e');
    }
  }

  Future<void> _startPedometerStream() async {
    try {
      if (Platform.isAndroid) {
        final status = await Permission.activityRecognition.request();
        if (!status.isGranted) {
          debugPrint('ACTIVITY_RECOGNITION permission denied: $status');
          return;
        }
      }

      await _pedometerSub?.cancel();
      _pedometerSub = Pedometer.stepCountStream.listen(
        _onPedometerEvent,
        onError: (Object error) {
          debugPrint('Pedometer stream error: $error');
        },
        cancelOnError: false,
      );
    } catch (e) {
      debugPrint('Pedometer init error: $e');
    }
  }

  Future<void> _onPedometerEvent(StepCount event) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final today = _todayKey(event.timeStamp);
      final savedDate = prefs.getString(_prefDateKey);

      int todaySteps = prefs.getInt(_prefTodayStepsKey) ?? 0;
      int? lastRaw = prefs.getInt(_prefLastRawKey);

      if (savedDate != today) {
        todaySteps = 0;
        _liveCalories = 0;
        await prefs.setInt(_prefTodayCaloriesKey, 0);
        lastRaw = event.steps;
      } else if (lastRaw == null) {
        // Trên iOS, CMPedometer bắt đầu từ 0 khi mở stream nên cộng trực tiếp;
        // trên Android, event.steps là tổng từ lúc khởi động máy nên lấy làm mốc.
        if (Platform.isIOS) {
          todaySteps += event.steps;
        }
        lastRaw = event.steps;
      } else {
        final delta =
            event.steps >= lastRaw ? (event.steps - lastRaw) : event.steps;
        if (delta > 0) {
          todaySteps += delta;
        }
        lastRaw = event.steps;
      }

      final merged = math.max(_liveSteps, todaySteps);
      await prefs.setString(_prefDateKey, today);
      await prefs.setInt(_prefTodayStepsKey, merged);
      await prefs.setInt(_prefLastRawKey, lastRaw);

      if (merged != _liveSteps) {
        _liveSteps = merged;
        notifyListeners();
        _scheduleBackendSync();
      }
    } catch (e) {
      debugPrint('Pedometer event handling error: $e');
    }
  }

  void _scheduleBackendSync() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(seconds: 3), () {
      _pushStepsToBackend();
    });
  }

  /// Đồng bộ từ Apple Health (iOS) hoặc Health Connect (Android/Samsung) và đẩy lên DB.
  Future<int?> syncTodaySteps({bool requestPermission = true}) async {
    if (kIsWeb || (!Platform.isIOS && !Platform.isAndroid)) {
      return null;
    }

    if (!_started) {
      _started = true;
      await _loadCachedTodaySteps();
      await _startPedometerStream();
    }

    if (!_isSyncingApi) {
      _isSyncingApi = true;
      try {
        await _health.configure();

        final types = [
          HealthDataType.STEPS,
          HealthDataType.ACTIVE_ENERGY_BURNED,
        ];
        final permissions = [
          HealthDataAccess.READ,
          HealthDataAccess.READ,
        ];

        bool? hasPermission = await _health.hasPermissions(
          types,
          permissions: permissions,
        );

        if (hasPermission != true && requestPermission) {
          hasPermission = await _health.requestAuthorization(
            types,
            permissions: permissions,
          );
        }

        if (hasPermission == true) {
          final now = DateTime.now();
          final startOfDay = DateTime(now.year, now.month, now.day);
          final prefs = await SharedPreferences.getInstance();
          bool changed = false;

          try {
            final healthSteps =
                await _health.getTotalStepsInInterval(startOfDay, now);
            if (healthSteps > _liveSteps) {
              _liveSteps = healthSteps;
              await prefs.setString(_prefDateKey, _todayKey(now));
              await prefs.setInt(_prefTodayStepsKey, _liveSteps);
              changed = true;
            }
          } catch (e) {
            debugPrint('Health steps sync error: $e');
          }

          try {
            final caloriePoints = await _health.getHealthIntervalDataFromTypes(
              startDate: startOfDay,
              endDate: now,
              types: const [HealthDataType.ACTIVE_ENERGY_BURNED],
              interval: const Duration(days: 1).inSeconds,
            );
            double totalKcal = 0;
            for (final point in caloriePoints) {
              final value = point.value;
              if (value is NumericHealthValue) {
                totalKcal += value.numericValue.toDouble();
              }
            }
            final healthCalories = totalKcal.round();
            if (healthCalories > _liveCalories) {
              _liveCalories = healthCalories;
              await prefs.setString(_prefDateKey, _todayKey(now));
              await prefs.setInt(_prefTodayCaloriesKey, _liveCalories);
              changed = true;
            }
          } catch (e) {
            debugPrint('Health calories sync error: $e');
          }

          if (changed) notifyListeners();
        }
      } catch (e) {
        debugPrint('Health API sync error (falling back to pedometer): $e');
      } finally {
        _isSyncingApi = false;
      }
    }

    await _pushStepsToBackend(force: true);
    return _liveSteps;
  }

  Future<void> _pushStepsToBackend({bool force = false}) async {
    if (!AppSession.instance.isLoggedIn) return;
    if (_liveSteps <= 0 && _liveCalories <= 0) return;
    if (!force &&
        _liveSteps == _lastSyncedSteps &&
        _liveCalories == _lastSyncedCalories) {
      return;
    }
    if (_isSyncingBackend) return;

    _isSyncingBackend = true;
    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final provider = Platform.isIOS ? 'APPLE_HEALTH' : 'HEALTH_CONNECT';
      final uid = AppSession.instance.userId ?? 0;
      final dateKey = _todayKey(now);

      await AppSession.instance.syncDailySteps(
        provider: provider,
        externalId: 'daily-steps-$uid-$dateKey',
        startedAt: startOfDay.toUtc(),
        endedAt: now.toUtc(),
        steps: _liveSteps,
        calories: _liveCalories > 0 ? _liveCalories : null,
      );
      _lastSyncedSteps = _liveSteps;
      _lastSyncedCalories = _liveCalories;
    } catch (e) {
      debugPrint('Backend health sync error: $e');
    } finally {
      _isSyncingBackend = false;
    }
  }
}
