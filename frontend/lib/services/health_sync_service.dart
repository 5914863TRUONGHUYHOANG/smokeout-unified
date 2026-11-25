import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show ChangeNotifier, debugPrint, kIsWeb;
import 'package:health/health.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';

class HealthSyncService extends ChangeNotifier {
  HealthSyncService._();
  static final HealthSyncService instance = HealthSyncService._();

  static const _prefDateKey = 'smokeout_steps_date';
  static const _prefTodayStepsKey = 'smokeout_steps_today';
  static const _prefTodayCaloriesKey = 'smokeout_calories_today';
  static const Duration _pollInterval = Duration(seconds: 3);

  final Health _health = Health();
  Timer? _pollTimer;

  int _liveSteps = 0;
  int _liveCalories = 0;
  int _lastSyncedSteps = -1;
  int _lastSyncedCalories = -1;
  bool _started = false;
  bool _hasSynced = false;
  bool _isSyncingApi = false;
  bool _isSyncingBackend = false;

  int get liveSteps => _liveSteps;
  int get liveCalories => _liveCalories;
  bool get hasSynced => _hasSynced;

  String _todayKey([DateTime? dt]) {
    final now = dt ?? DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  /// Bắt đầu đồng bộ số bước chân & calo từ Health API (Apple Health / Health Connect) mỗi 3 giây.
  Future<void> startRealtimeTracking() async {
    if (kIsWeb || (!Platform.isIOS && !Platform.isAndroid)) return;

    await _loadCachedTodaySteps();

    if (!_started) {
      _started = true;
      await syncTodaySteps(requestPermission: true);
      _pollTimer?.cancel();
      _pollTimer = Timer.periodic(_pollInterval, (_) {
        syncTodaySteps(requestPermission: false);
      });
    } else {
      await syncTodaySteps(requestPermission: false);
    }
  }

  void stopTracking() {
    _pollTimer?.cancel();
    _pollTimer = null;
    _started = false;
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
        if (cachedSteps != _liveSteps) {
          _liveSteps = cachedSteps;
          changed = true;
        }
        if (cachedCalories != _liveCalories) {
          _liveCalories = cachedCalories;
          changed = true;
        }
        if (changed) notifyListeners();
      } else {
        await _resetDailyCache(prefs, today);
      }
    } catch (e) {
      debugPrint('HealthSyncService cache error: $e');
    }
  }

  Future<void> _resetDailyCache(SharedPreferences prefs, String today) async {
    _liveSteps = 0;
    _liveCalories = 0;
    _lastSyncedSteps = -1;
    _lastSyncedCalories = -1;
    await prefs.setString(_prefDateKey, today);
    await prefs.setInt(_prefTodayStepsKey, 0);
    await prefs.setInt(_prefTodayCaloriesKey, 0);
  }

  /// Đồng bộ từ Apple Health (iOS) hoặc Health Connect (Android/Samsung) và đẩy lên DB khi có thay đổi.
  Future<int?> syncTodaySteps({
    bool requestPermission = true,
    bool forceBackendSync = false,
  }) async {
    if (kIsWeb || (!Platform.isIOS && !Platform.isAndroid)) {
      return null;
    }

    if (_isSyncingApi) {
      return _liveSteps;
    }

    _isSyncingApi = true;
    try {
      await _health.configure();

      const types = [
        HealthDataType.STEPS,
        HealthDataType.ACTIVE_ENERGY_BURNED,
      ];
      const permissions = [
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
        final today = _todayKey(now);
        final startOfDay = DateTime(now.year, now.month, now.day);
        final prefs = await SharedPreferences.getInstance();
        bool changed = false;

        if (prefs.getString(_prefDateKey) != today) {
          await _resetDailyCache(prefs, today);
          changed = true;
        }

        try {
          final healthSteps =
              await _health.getTotalStepsInInterval(startOfDay, now);
          if (healthSteps != _liveSteps) {
            _liveSteps = healthSteps;
            await prefs.setString(_prefDateKey, today);
            await prefs.setInt(_prefTodayStepsKey, _liveSteps);
            changed = true;
          }
          _hasSynced = true;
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
          if (healthCalories != _liveCalories) {
            _liveCalories = healthCalories;
            await prefs.setString(_prefDateKey, today);
            await prefs.setInt(_prefTodayCaloriesKey, _liveCalories);
            changed = true;
          }
        } catch (e) {
          debugPrint('Health calories sync error: $e');
        }

        if (changed) notifyListeners();
      }
    } catch (e) {
      debugPrint('Health API sync error: $e');
    } finally {
      _isSyncingApi = false;
    }

    await _pushStepsToBackend(force: forceBackendSync);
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
