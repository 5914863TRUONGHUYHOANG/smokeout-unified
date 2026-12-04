import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class UserProfileData {
  final int userId;
  final String email;
  final String nickname;
  final String fitnessLevel;
  final List<String> healthFlags;
  final DateTime quitStartDate;
  final int dailyCigaretteCount;
  final int packPrice;

  const UserProfileData({
    required this.userId,
    required this.email,
    required this.nickname,
    required this.fitnessLevel,
    required this.healthFlags,
    required this.quitStartDate,
    required this.dailyCigaretteCount,
    required this.packPrice,
  });

  factory UserProfileData.fromJson(Map<String, dynamic> json) {
    return UserProfileData(
      userId: _toInt(json['userId'] ?? json['user_id']),
      email: (json['email'] ?? '').toString(),
      nickname: (json['nickname'] ?? json['username'] ?? '').toString(),
      fitnessLevel: (json['fitnessLevel'] ?? json['fitness_level'] ?? 'BEGINNER')
          .toString(),
      healthFlags: (json['healthFlags'] ?? json['health_flags'] ?? const [])
          .map<String>((e) => e.toString())
          .toList(),
      quitStartDate: DateTime.tryParse(
              (json['quitStartDate'] ?? json['quit_start_date'] ?? '').toString()) ??
          DateTime.now(),
      dailyCigaretteCount:
          _toInt(json['dailyCigaretteCount'] ?? json['daily_cigarette_count']),
      packPrice: _toInt(json['packPrice'] ?? json['pack_price'], fallback: 4500),
    );
  }
}

class SmokingSummary {
  final int smokeFreeDays;
  final int cigarettesAvoided;
  final int savedMoney;
  final DateTime streakStartDate;

  const SmokingSummary({
    required this.smokeFreeDays,
    required this.cigarettesAvoided,
    required this.savedMoney,
    required this.streakStartDate,
  });

  factory SmokingSummary.fromJson(Map<String, dynamic> json) {
    return SmokingSummary(
      smokeFreeDays: _toInt(json['smokeFreeDays']),
      cigarettesAvoided: _toInt(json['cigarettesAvoided']),
      savedMoney: _toInt(json['savedMoney']),
      streakStartDate:
          DateTime.tryParse((json['streakStartDate'] ?? '').toString()) ??
              DateTime.now(),
    );
  }
}

class ActivitySummary {
  final int todaySteps;
  final int todayCalories;
  final int todayExerciseMinutes;
  final int totalExerciseCount;
  final int totalExerciseMinutes;

  const ActivitySummary({
    required this.todaySteps,
    required this.todayCalories,
    required this.todayExerciseMinutes,
    required this.totalExerciseCount,
    required this.totalExerciseMinutes,
  });

  factory ActivitySummary.fromJson(Map<String, dynamic> json) {
    return ActivitySummary(
      todaySteps: _toInt(json['todaySteps']),
      todayCalories: _toInt(json['todayCalories']),
      todayExerciseMinutes: _toInt(json['todayExerciseMinutes']),
      totalExerciseCount: _toInt(json['totalExerciseCount']),
      totalExerciseMinutes: _toInt(json['totalExerciseMinutes']),
    );
  }
}

class PointsSummaryData {
  final int totalPoints;
  final int weeklyPoints;
  final int monthlyPoints;
  final int currentRank;
  final int weeklyRank;
  final int aiExerciseEarnedToday;
  final int aiExerciseDailyCap;
  final int? nextMilestoneDay;
  final int? nextMilestonePoints;

  const PointsSummaryData({
    required this.totalPoints,
    required this.weeklyPoints,
    required this.monthlyPoints,
    required this.currentRank,
    required this.weeklyRank,
    required this.aiExerciseEarnedToday,
    required this.aiExerciseDailyCap,
    this.nextMilestoneDay,
    this.nextMilestonePoints,
  });

  factory PointsSummaryData.fromJson(Map<String, dynamic> json) {
    final next = json['nextMilestone'];
    return PointsSummaryData(
      totalPoints: _toInt(json['totalPoints']),
      weeklyPoints: _toInt(json['weeklyPoints']),
      monthlyPoints: _toInt(json['monthlyPoints']),
      currentRank: _toInt(json['currentRank'], fallback: 1),
      weeklyRank: _toInt(json['weeklyRank'], fallback: 1),
      aiExerciseEarnedToday: _toInt(json['aiExerciseEarnedToday']),
      aiExerciseDailyCap: _toInt(json['aiExerciseDailyCap'], fallback: 50),
      nextMilestoneDay: next is Map ? _toInt(next['day']) : null,
      nextMilestonePoints: next is Map ? _toInt(next['points']) : null,
    );
  }
}

class NotificationSettingsData {
  final bool exerciseReminder;
  final bool quitReminder;
  final bool rankingAlert;

  const NotificationSettingsData({
    required this.exerciseReminder,
    required this.quitReminder,
    required this.rankingAlert,
  });

  factory NotificationSettingsData.fromJson(Map<String, dynamic> json) {
    return NotificationSettingsData(
      exerciseReminder: json['exerciseReminder'] != false,
      quitReminder: json['quitReminder'] != false,
      rankingAlert: json['rankingAlert'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'exerciseReminder': exerciseReminder,
        'quitReminder': quitReminder,
        'rankingAlert': rankingAlert,
      };
}

class UserSummary {
  final UserProfileData user;
  final SmokingSummary smoking;
  final ActivitySummary activity;
  final PointsSummaryData points;
  final NotificationSettingsData notifications;

  const UserSummary({
    required this.user,
    required this.smoking,
    required this.activity,
    required this.points,
    required this.notifications,
  });

  factory UserSummary.fromJson(Map<String, dynamic> json) {
    return UserSummary(
      user: UserProfileData.fromJson(Map<String, dynamic>.from(json['user'] ?? {})),
      smoking:
          SmokingSummary.fromJson(Map<String, dynamic>.from(json['smoking'] ?? {})),
      activity:
          ActivitySummary.fromJson(Map<String, dynamic>.from(json['activity'] ?? {})),
      points:
          PointsSummaryData.fromJson(Map<String, dynamic>.from(json['points'] ?? {})),
      notifications: NotificationSettingsData.fromJson(
          Map<String, dynamic>.from(json['notifications'] ?? {})),
    );
  }
}

class RankingEntry {
  final int rank;
  final int userId;
  final String nickname;
  final int totalPoints;
  final int weeklyPoints;
  final int points;

  const RankingEntry({
    required this.rank,
    required this.userId,
    required this.nickname,
    required this.totalPoints,
    required this.weeklyPoints,
    required this.points,
  });

  factory RankingEntry.fromJson(Map<String, dynamic> json) {
    final total = _toInt(json['total_points'] ?? json['totalPoints']);
    final weekly = _toInt(json['weekly_points'] ?? json['weeklyPoints']);
    return RankingEntry(
      rank: _toInt(json['rank'], fallback: 1),
      userId: _toInt(json['user_id'] ?? json['userId']),
      nickname: (json['nickname'] ?? '사용자').toString(),
      totalPoints: total,
      weeklyPoints: weekly,
      points: _toInt(json['points'], fallback: total),
    );
  }
}

class ExerciseCompletionResult {
  final int exerciseLogId;
  final String status;
  final String reason;
  final int pointsGranted;
  final int dailyGoalBonusGranted;
  final String pointsReason;

  const ExerciseCompletionResult({
    required this.exerciseLogId,
    required this.status,
    required this.reason,
    required this.pointsGranted,
    required this.dailyGoalBonusGranted,
    required this.pointsReason,
  });
}

class MilestoneClaimResult {
  final int smokeFreeDays;
  final int totalPointsGranted;
  final List<int> grantedDays;

  const MilestoneClaimResult({
    required this.smokeFreeDays,
    required this.totalPointsGranted,
    required this.grantedDays,
  });
}

class AttendanceResult {
  final bool checkedInToday;
  final int streakDays;
  final int attendancePointsGranted;
  final int milestonePointsGranted;
  final int totalPointsGranted;

  const AttendanceResult({
    required this.checkedInToday,
    required this.streakDays,
    required this.attendancePointsGranted,
    required this.milestonePointsGranted,
    required this.totalPointsGranted,
  });

  factory AttendanceResult.fromJson(Map<String, dynamic> json) {
    return AttendanceResult(
      checkedInToday: json['checkedInToday'] == true,
      streakDays: _toInt(json['streakDays']),
      attendancePointsGranted: _toInt(json['attendancePointsGranted']),
      milestonePointsGranted: _toInt(json['milestonePointsGranted']),
      totalPointsGranted: _toInt(json['totalPointsGranted']),
    );
  }
}

class PasswordResetRequestResult {
  final String email;
  final int expiresInSeconds;
  final String deliveryMode;
  final String? devCode;
  final String message;

  const PasswordResetRequestResult({
    required this.email,
    required this.expiresInSeconds,
    required this.deliveryMode,
    required this.message,
    this.devCode,
  });
}

int _toInt(dynamic v, {int fallback = 0}) {
  if (v is num) return v.toInt();
  return int.tryParse(v?.toString() ?? '') ?? fallback;
}

String formatNumber(int value) {
  final str = value.abs().toString();
  final buf = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    final posFromRight = str.length - i;
    if (i > 0 && posFromRight % 3 == 0) buf.write(',');
    buf.write(str[i]);
  }
  return value < 0 ? '-${buf.toString()}' : buf.toString();
}

/// 앱 전역 백엔드 통신 및 로그인 세션 관리자
class AppSession extends ChangeNotifier {
  AppSession._();
  static final AppSession instance = AppSession._();

  static const String _configuredBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    //defaultValue: 'http://192.168.0.162:3000', //run on Mac
    defaultValue: 'http://35.223.122.189:3000', //run on cloud
  );
  static const String _devUserId = String.fromEnvironment(
    'API_USER_ID',
    defaultValue: '',
  );

  static String get baseUrl =>
      _configuredBaseUrl.replaceFirst(RegExp(r'/$'), '');

  static const String _prefUserIdKey = 'smokeout_logged_in_user_id';

  int? _userId;
  UserSummary? _summary;
  bool _loadingSummary = false;
  String? _lastError;

  Future<void> restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedId = prefs.getInt(_prefUserIdKey);
      if (savedId != null && savedId > 0) {
        _userId = savedId;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> _saveUserId(int id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_prefUserIdKey, id);
    } catch (_) {}
  }

  Future<void> _clearSavedUserId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefUserIdKey);
    } catch (_) {}
  }

  int? get userId {
    if (_userId != null) return _userId;
    final parsed = int.tryParse(_devUserId.trim());
    return (parsed != null && parsed > 0) ? parsed : null;
  }

  bool get isLoggedIn => userId != null;
  UserSummary? get summary => _summary;
  bool get isLoadingSummary => _loadingSummary;
  String? get lastError => _lastError;

  Map<String, String> get authHeaders {
    final id = userId;
    if (id == null || id <= 0) {
      throw const ApiException('로그인이 필요합니다. 먼저 로그인해 주세요.', statusCode: 401);
    }
    return {
      'Content-Type': 'application/json; charset=utf-8',
      'Accept': 'application/json',
      'x-user-id': '$id',
    };
  }

  Map<String, String> get publicHeaders => const {
        'Content-Type': 'application/json; charset=utf-8',
        'Accept': 'application/json',
      };

  Future<UserSummary> login({
    required String email,
    required String password,
  }) async {
    final body = await _postJson(
      '/api/auth/login',
      headers: publicHeaders,
      payload: {'email': email.trim(), 'password': password},
      actionName: '로그인',
    );
    final data = Map<String, dynamic>.from(body['data'] ?? {});
    final id = _toInt(data['userId'] ?? data['user_id']);
    if (id <= 0) {
      throw const ApiException('로그인 응답에 사용자 ID가 없습니다.');
    }
    _userId = id;
    await _saveUserId(id);
    notifyListeners();
    return refreshSummary();
  }

  Future<UserSummary> signup({
    required String email,
    required String password,
    required String nickname,
    int dailyCigaretteCount = 10,
    int packPrice = 4500,
    String fitnessLevel = 'BEGINNER',
    List<String> healthFlags = const [],
  }) async {
    final body = await _postJson(
      '/api/auth/signup',
      headers: publicHeaders,
      payload: {
        'email': email.trim(),
        'password': password,
        'nickname': nickname.trim(),
        'dailyCigaretteCount': dailyCigaretteCount,
        'packPrice': packPrice,
        'fitnessLevel': fitnessLevel,
        'healthFlags': healthFlags,
      },
      actionName: '회원가입',
    );
    final data = Map<String, dynamic>.from(body['data'] ?? {});
    final id = _toInt(data['userId'] ?? data['user_id']);
    if (id <= 0) {
      throw const ApiException('회원가입 응답에 사용자 ID가 없습니다.');
    }
    _userId = id;
    await _saveUserId(id);
    notifyListeners();
    return refreshSummary();
  }

  void logout() {
    _userId = null;
    _summary = null;
    _lastError = null;
    _clearSavedUserId();
    notifyListeners();
  }

  Future<PasswordResetRequestResult> requestPasswordReset({
    required String email,
  }) async {
    final body = await _postJson(
      '/api/auth/password-reset/request',
      headers: publicHeaders,
      payload: {'email': email.trim()},
      actionName: '인증 코드 발송',
    );
    final data = Map<String, dynamic>.from(body['data'] ?? {});
    return PasswordResetRequestResult(
      email: (data['email'] ?? email.trim()).toString(),
      expiresInSeconds: _toInt(data['expiresInSeconds'], fallback: 600),
      deliveryMode: (data['deliveryMode'] ?? 'smtp').toString(),
      devCode: data['devCode']?.toString(),
      message: (body['message'] ?? '인증 코드가 이메일로 발송되었습니다.').toString(),
    );
  }

  Future<void> verifyPasswordResetCode({
    required String email,
    required String code,
  }) async {
    await _postJson(
      '/api/auth/password-reset/verify',
      headers: publicHeaders,
      payload: {
        'email': email.trim(),
        'code': code.trim(),
      },
      actionName: '인증 코드 확인',
    );
  }

  Future<String> confirmPasswordReset({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final body = await _postJson(
      '/api/auth/password-reset/confirm',
      headers: publicHeaders,
      payload: {
        'email': email.trim(),
        'code': code.trim(),
        'newPassword': newPassword,
      },
      actionName: '비밀번호 변경',
    );
    return (body['message'] ?? '비밀번호가 성공적으로 변경되었습니다.').toString();
  }

  Future<UserSummary> refreshSummary() async {
    _loadingSummary = true;
    _lastError = null;
    notifyListeners();
    try {
      final json = await _getJson(
        '/api/me/summary',
        headers: authHeaders,
        actionName: '내 정보 조회',
      );
      final parsed = UserSummary.fromJson(Map<String, dynamic>.from(json));
      _summary = parsed;
      return parsed;
    } catch (e) {
      _lastError = e.toString();
      rethrow;
    } finally {
      _loadingSummary = false;
      notifyListeners();
    }
  }

  Future<UserProfileData> updateProfile({
    String? nickname,
    String? email,
    int? dailyCigaretteCount,
    int? packPrice,
    String? fitnessLevel,
    List<String>? healthFlags,
  }) async {
    final payload = <String, dynamic>{};
    if (nickname != null) payload['nickname'] = nickname.trim();
    if (email != null) payload['email'] = email.trim();
    if (dailyCigaretteCount != null) {
      payload['dailyCigaretteCount'] = dailyCigaretteCount;
    }
    if (packPrice != null) payload['packPrice'] = packPrice;
    if (fitnessLevel != null) payload['fitnessLevel'] = fitnessLevel;
    if (healthFlags != null) payload['healthFlags'] = healthFlags;

    final json = await _putJson(
      '/api/profile',
      headers: authHeaders,
      payload: payload,
      actionName: '프로필 수정',
    );
    final updated = UserProfileData.fromJson(Map<String, dynamic>.from(json));
    await refreshSummary();
    return updated;
  }

  Future<NotificationSettingsData> updateNotificationSettings(
    NotificationSettingsData settings,
  ) async {
    final json = await _putJson(
      '/api/settings/notifications',
      headers: authHeaders,
      payload: settings.toJson(),
      actionName: '알림 설정 저장',
    );
    final updated =
        NotificationSettingsData.fromJson(Map<String, dynamic>.from(json));
    if (_summary != null) {
      _summary = UserSummary(
        user: _summary!.user,
        smoking: _summary!.smoking,
        activity: _summary!.activity,
        points: _summary!.points,
        notifications: updated,
      );
      notifyListeners();
    }
    return updated;
  }

  Future<List<RankingEntry>> fetchRankings({
    required bool weekly,
    int limit = 50,
  }) async {
    final period = weekly ? 'weekly' : 'total';
    final raw = await _getJson(
      '/api/rankings?period=$period&limit=$limit',
      headers: authHeaders,
      actionName: '랭킹 조회',
    );
    if (raw is! List) {
      throw const ApiException('랭킹 응답 형식이 올바르지 않습니다.');
    }
    return raw
        .map((e) => RankingEntry.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
  }

  Future<MilestoneClaimResult> claimMilestones() async {
    final json = await _postJson(
      '/api/points/claim-milestones',
      headers: authHeaders,
      payload: const {},
      actionName: '금연 보상 받기',
    );
    final grantedRaw = (json['granted'] as List?) ?? const [];
    int totalPts = 0;
    final days = <int>[];
    for (final item in grantedRaw) {
      if (item is Map) {
        totalPts += _toInt(item['points']);
        days.add(_toInt(item['day']));
      }
    }
    await refreshSummary();
    return MilestoneClaimResult(
      smokeFreeDays: _toInt(json['smokeFreeDays']),
      totalPointsGranted: totalPts,
      grantedDays: days,
    );
  }

  Future<AttendanceResult> recordAttendance() async {
    final json = await _postJson(
      '/api/attendance/check-in',
      headers: authHeaders,
      payload: const {},
      actionName: '출석 처리',
    );
    return AttendanceResult.fromJson(json);
  }

  Future<void> recordSmokeLog({
    required int cigarettesSmoked,
    String? triggerCause,
  }) async {
    await _postJson(
      '/api/smoke-logs',
      headers: authHeaders,
      payload: {
        'cigarettesSmoked': cigarettesSmoked,
        if (triggerCause != null && triggerCause.trim().isNotEmpty)
          'triggerCause': triggerCause.trim(),
      },
      actionName: '흡연 기록',
    );
    await refreshSummary();
  }

  /// 운동 완료 기록 + 수동 헬스 기록 동기화로 검증 및 포인트 지급까지 일괄 처리
  Future<ExerciseCompletionResult> completeExercise({
    required int exerciseId,
    int? recommendationId,
    int? symptomLogId,
    required int durationMinutes,
    required String category,
    required String difficulty,
    int? intensityAfter,
  }) async {
    final safeDuration = durationMinutes.clamp(1, 600);
    final completedAt = DateTime.now().toUtc();
    final startedAt = completedAt.subtract(Duration(minutes: safeDuration));

    // 1) 운동 로그 저장
    final logJson = await _postJson(
      '/api/exercise-logs',
      headers: authHeaders,
      payload: {
        'exerciseId': exerciseId,
        if (recommendationId != null && recommendationId > 0)
          'recommendationId': recommendationId,
        if (symptomLogId != null && symptomLogId > 0)
          'symptomLogId': symptomLogId,
        'startedAt': startedAt.toIso8601String(),
        'completedAt': completedAt.toIso8601String(),
        'durationCompleted': safeDuration,
        if (intensityAfter != null) 'intensityAfter': intensityAfter.clamp(0, 10),
      },
      actionName: '운동 완료 기록',
    );

    final logId = _toInt(logJson['exerciseLogId']);
    String status = (logJson['status'] ?? 'PENDING').toString();
    String reason = (logJson['reason'] ?? '').toString();
    Map<String, dynamic> pointsObj =
        Map<String, dynamic>.from(logJson['points'] ?? {});
    int pointsGranted = _toInt(pointsObj['granted']);
    int dailyGoalBonusGranted = _toInt(logJson['dailyGoalBonusGranted']);
    String pointsReason = (pointsObj['reason'] ?? '').toString();

    // 2) 웨어러블 데이터가 없어 PENDING인 경우, 앱 내 수행 기록(MANUAL)을 등록해 자동 검증 실행
    if (status == 'PENDING') {
      final estimatedCalories = _estimateCalories(safeDuration, difficulty);
      final estimatedSteps = _estimateSteps(safeDuration, category);
      final healthJson = await _postJson(
        '/api/health/records',
        headers: authHeaders,
        payload: {
          'provider': 'MANUAL',
          'records': [
            {
              'externalId':
                  'app-log-$logId-${completedAt.millisecondsSinceEpoch}',
              'activityType': category,
              'startedAt': startedAt.toIso8601String(),
              'endedAt': completedAt.toIso8601String(),
              if (estimatedSteps > 0) 'steps': estimatedSteps,
              'calories': estimatedCalories,
            },
          ],
        },
        actionName: '운동 활동 동기화',
      );

      final reverified = (healthJson['reverified'] as List?) ?? const [];
      for (final item in reverified) {
        if (item is Map && _toInt(item['exerciseLogId']) == logId) {
          status = (item['status'] ?? status).toString();
          reason = (item['reason'] ?? reason).toString();
          final pts = Map<String, dynamic>.from(item['points'] ?? {});
          pointsGranted = _toInt(pts['granted']);
          dailyGoalBonusGranted = _toInt(item['dailyGoalBonusGranted']);
          pointsReason = (pts['reason'] ?? '').toString();
          break;
        }
      }
    }

    // 3) 홈/랭킹/MY 데이터 최신화
    try {
      await refreshSummary();
    } catch (_) {}

    return ExerciseCompletionResult(
      exerciseLogId: logId,
      status: status,
      reason: reason,
      pointsGranted: pointsGranted,
      dailyGoalBonusGranted: dailyGoalBonusGranted,
      pointsReason: pointsReason,
    );
  }

  int _estimateCalories(int minutes, String difficulty) {
    final perMin = switch (difficulty) {
      '높음' || 'HIGH' => 9,
      '보통' || 'MEDIUM' => 6,
      _ => 4,
    };
    return minutes * perMin;
  }

  int _estimateSteps(int minutes, String category) {
    if (category == '걷기' || category == 'WALKING') return minutes * 100;
    if (category == '유산소' || category == 'CARDIO') return minutes * 130;
    return 0;
  }

  Future<void> syncDailySteps({
    required String provider,
    required String externalId,
    required DateTime startedAt,
    required DateTime endedAt,
    required int steps,
    int? calories,
  }) async {
    await _postJson(
      '/api/health/records',
      headers: authHeaders,
      payload: {
        'provider': provider,
        'records': [
          {
            'externalId': externalId,
            'activityType': 'WALKING',
            'startedAt': startedAt.toIso8601String(),
            'endedAt': endedAt.toIso8601String(),
            'steps': steps,
            if (calories != null) 'calories': calories,
          },
        ],
      },
      actionName: '활동량 동기화',
    );
    try {
      await refreshSummary();
    } catch (_) {}
  }

  Future<dynamic> _getJson(
    String path, {
    required Map<String, String> headers,
    required String actionName,
  }) async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl$path'), headers: headers)
          .timeout(const Duration(seconds: 20));
      return _handleResponse(res, actionName);
    } on TimeoutException {
      throw ApiException('$actionName 응답 시간이 초과되었습니다.');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('서버에 연결할 수 없습니다. ($e)');
    }
  }

  Future<Map<String, dynamic>> _postJson(
    String path, {
    required Map<String, String> headers,
    required Map<String, dynamic> payload,
    required String actionName,
  }) async {
    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl$path'),
            headers: headers,
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 30));
      final parsed = _handleResponse(res, actionName);
      return parsed is Map
          ? Map<String, dynamic>.from(parsed)
          : <String, dynamic>{'data': parsed};
    } on TimeoutException {
      throw ApiException('$actionName 응답 시간이 초과되었습니다.');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('서버에 연결할 수 없습니다. ($e)');
    }
  }

  Future<Map<String, dynamic>> _putJson(
    String path, {
    required Map<String, String> headers,
    required Map<String, dynamic> payload,
    required String actionName,
  }) async {
    try {
      final res = await http
          .put(
            Uri.parse('$baseUrl$path'),
            headers: headers,
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 20));
      final parsed = _handleResponse(res, actionName);
      return parsed is Map
          ? Map<String, dynamic>.from(parsed)
          : <String, dynamic>{'data': parsed};
    } on TimeoutException {
      throw ApiException('$actionName 응답 시간이 초과되었습니다.');
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException('서버에 연결할 수 없습니다. ($e)');
    }
  }

  dynamic _handleResponse(http.Response res, String actionName) {
    dynamic decoded;
    if (res.body.isNotEmpty) {
      try {
        decoded = jsonDecode(res.body);
      } catch (_) {
        decoded = null;
      }
    }
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return decoded;
    }
    final msg = decoded is Map
        ? (decoded['message'] ?? decoded['error'] ?? '').toString().trim()
        : '';
    throw ApiException(
      msg.isNotEmpty ? msg : '$actionName 실패 (HTTP ${res.statusCode})',
      statusCode: res.statusCode,
    );
  }
}
