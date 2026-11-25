import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

import 'exercise_dialog.dart';
import 'exercise_detail.dart';
import 'services/api_client.dart';

const Color cream = Color.fromRGBO(248, 248, 236, 1.0);
const Color card = Color.fromRGBO(253, 253, 246, 1.0);
const Color darkGreen = Color.fromRGBO(63, 92, 43, 1.0);
const Color green = Color.fromRGBO(91, 126, 61, 1.0);
const Color lightGreen = Color.fromRGBO(232, 242, 207, 1.0);
const Color litGreen = Color(0xFFEEF2DE);
const Color borderGreen = Color.fromRGBO(210, 220, 190, 1.0);
const Color textGray = Color.fromRGBO(95, 95, 85, 1.0);

class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({super.key});

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  static const Map<String, String> _symptomLabels = {
    'CRAVING': '흡연 욕구',
    'STRESS': '스트레스',
    'ANXIETY': '불안',
    'IRRITABILITY': '짜증',
    'FATIGUE': '피로',
    'INSOMNIA': '불면',
    'RESTLESSNESS': '안절부절',
    'COUGH': '기침',
  };

  static const Map<String, String> _locationLabels = {
    'ANY': '전체',
    'INDOOR': '실내',
    'OUTDOOR': '실외',
  };

  double cravingLevel = 5; // 탭을 전환해도 IndexedStack이 상태를 유지
  int selectedDuration = 0;
  String selectedSymptom = 'CRAVING';
  String selectedLocation = 'ANY';
  bool hasEquipment = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F0),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: cream,
        elevation: 0,
        toolbarHeight: 130,
        titleSpacing: 0,
        title: Stack(
          children: [
            Image.asset(
              'assets/SmokeOut_exercise.png',
              width: double.infinity,
              height: 130,
              fit: BoxFit.cover,
            ),
            const Positioned(
              left: 25,
              top: 25,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 15),
                  Row(
                    children: [
                      Text(
                        '운동',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                          color: darkGreen,
                        ),
                      ),
                      Icon(Icons.eco, color: green, size: 22),
                    ],
                  ),
                  SizedBox(height: 5),
                  Text(
                    'AI가 도와주는 맞춤형 운동',
                    style: TextStyle(fontSize: 12, color: textGray),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 700),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: card,
                          border: Border.all(color: borderGreen, width: 1.5),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              '지금 나에게 맞는 운동을 찾아보세요',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w700,
                                color: darkGreen,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 16),

                           /* // 현재 증상 선택
                            const Text(
                              '현재 증상',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: darkGreen,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _symptomLabels.entries.map((entry) {
                                final selected = selectedSymptom == entry.key;
                                return ChoiceChip(
                                  label: Text(entry.value),
                                  selected: selected,
                                  onSelected: (_) => setState(
                                      () => selectedSymptom = entry.key),
                                  selectedColor: green,
                                  backgroundColor: const Color(0xFFFDFDF6),
                                  side: BorderSide(
                                    color: selected ? green : borderGreen,
                                  ),
                                  labelStyle: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: selected ? Colors.white : darkGreen,
                                  ),
                                  showCheckmark: false,
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 16),
*/
                            // 욕구 강도
                            Column(
                              children: [
                                Row(
                                  children: [
                                    const Row(
                                      children: [
                                        Text(
                                          '욕구 강도',
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: darkGreen,
                                          ),
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          '(0~10)',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w400,
                                            color: textGray,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Spacer(),
                                    Container(
                                      width: 70,
                                      height: 30,
                                      decoration: BoxDecoration(
                                        border: Border.all(color: borderGreen),
                                        color: litGreen,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Center(
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              cravingLevel.toInt().toString(),
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: darkGreen,
                                              ),
                                            ),
                                            const Text(
                                              ' / 10',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: textGray,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Slider(
                                  min: 0,
                                  value: cravingLevel,
                                  max: 10,
                                  divisions: 10,
                                  activeColor: green,
                                  onChanged: (double newValue) {
                                    setState(() => cravingLevel = newValue);
                                  },
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 14),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('0', style: TextStyle(fontSize: 12)),
                                      Text('2', style: TextStyle(fontSize: 12)),
                                      Text('4', style: TextStyle(fontSize: 12)),
                                      Text('6', style: TextStyle(fontSize: 12)),
                                      Text('8', style: TextStyle(fontSize: 12)),
                                      Text('10',
                                          style: TextStyle(fontSize: 12)),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            // 운동 시간
                            const Text(
                              '운동 시간',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: darkGreen,
                              ),
                            ),
                            const SizedBox(height: 8),
                            SegmentedButton<int>(
                              segments: const [
                                ButtonSegment(value: 0, label: Text('전체')),
                                ButtonSegment(value: 5, label: Text('5분')),
                                ButtonSegment(value: 10, label: Text('10분')),
                                ButtonSegment(value: 15, label: Text('15분')),
                                ButtonSegment(value: 30, label: Text('30분')),
                              ],
                              selected: {selectedDuration},
                              onSelectionChanged: (Set<int> newSelection) {
                                setState(() {
                                  selectedDuration = newSelection.first;
                                });
                              },
                              showSelectedIcon: false,
                              style: _segmentStyle(),
                            ),

                            const SizedBox(height: 16),

                            // 장소 + 기구 여부
                            /*Row(
                              children: [
                                const Text(
                                  '장소',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: darkGreen,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: SegmentedButton<String>(
                                    segments: const [
                                      ButtonSegment(
                                          value: 'ANY', label: Text('전체')),
                                      ButtonSegment(
                                          value: 'INDOOR', label: Text('실내')),
                                      ButtonSegment(
                                          value: 'OUTDOOR', label: Text('실외')),
                                    ],
                                    selected: {selectedLocation},
                                    onSelectionChanged: (s) => setState(
                                        () => selectedLocation = s.first),
                                    showSelectedIcon: false,
                                    style: _segmentStyle(),
                                  ),
                                ),
                              ],
                            ),
                          *
                            const SizedBox(height: 10),
                          */
                            /*Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  '운동 기구 사용 가능 (줄넘기·수건 등)',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: textGray,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Switch(
                                  value: hasEquipment,
                                  activeThumbColor: green,
                                  onChanged: (v) =>
                                      setState(() => hasEquipment = v),
                                ),
                              ],
                            ),

                            const SizedBox(height: 18),
                          */
                            // 운동 추천 버튼
                            SizedBox(
                              height: 50,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  final level = cravingLevel;
                                  final duration = selectedDuration;
                                  final symptom = selectedSymptom;
                                  final location = selectedLocation;
                                  final equipment = hasEquipment;

                                  showDialog<void>(
                                    context: context,
                                    builder: (context) {
                                      return ExerciseRecommendDialog(
                                        cravingLevel: level,
                                        selectedDuration: duration,
                                        symptomLabel:
                                            _symptomLabels[symptom] ?? '흡연 욕구',
                                        locationLabel:
                                            '장소 ${_locationLabels[location] ?? '전체'}',
                                        loadRecommendations: () =>
                                            ExerciseApi.recommend(
                                          symptomType: symptom,
                                          cravingLevel: level,
                                          selectedDuration: duration,
                                          location: location,
                                          hasEquipment: equipment,
                                        ),
                                      );
                                    },
                                  );
                                },
                                icon: const Icon(Icons.auto_awesome, size: 19),
                                label: const Text(
                                  '맞춤 운동 추천받기',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: darkGreen,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  ButtonStyle _segmentStyle() {
    return ButtonStyle(
      textStyle: WidgetStateProperty.all(
        const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected) ? Colors.white : darkGreen;
      }),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? green
            : const Color(0xFFFDFDF6);
      }),
      side: WidgetStateProperty.all(const BorderSide(color: borderGreen)),
    );
  }
}

// ========================================
// 운동 추천 API 통신 (백엔드 /api/recommendations 연동)
// ========================================
class ExerciseApi {
  static String get _baseUrl => AppSession.baseUrl;

  static Future<List<ExerciseData>> recommend({
    String symptomType = 'CRAVING',
    required double cravingLevel,
    required int selectedDuration,
    String location = 'ANY',
    bool hasEquipment = false,
  }) async {
    try {
      final headers = AppSession.instance.authHeaders;
      final response = await http
          .post(
            Uri.parse('$_baseUrl/api/recommendations'),
            headers: headers,
            body: jsonEncode({
              'symptomType': symptomType,
              'cravingLevel': cravingLevel.round().clamp(0, 10),
              'availableMinutes': selectedDuration == 0 ? 120 : selectedDuration,
              'location': location,
              'hasEquipment': hasEquipment,
            }),
          )
          .timeout(const Duration(seconds: 30));

      _checkStatus(response, '운동 추천 요청');
      final body = _parseJson(response.body);
      if (body is! Map) {
        throw const ExerciseApiException('추천 API 응답 형식이 올바르지 않습니다.');
      }
      final map = Map<String, dynamic>.from(body);
      final recommendationId =
          _asInt(_first(map, ['recommendationId', 'recommendation_id']));
      final symptomLogId =
          _asInt(_first(map, ['symptomLogId', 'symptom_log_id']));
      final source = _asText(_first(map, ['source']));
      final primaryReason = _asText(_first(map, ['reason']));

      final primaryRaw = map['exercise'];
      final alternativesRaw = (map['alternatives'] as List?) ?? const [];

      final rawItems = <Map<String, dynamic>>[];
      if (primaryRaw is Map) {
        rawItems.add({
          ...Map<String, dynamic>.from(primaryRaw),
          '_isPrimary': true,
          '_reason': primaryReason,
        });
      }
      for (final alt in alternativesRaw) {
        if (alt is Map) {
          rawItems.add({
            ...Map<String, dynamic>.from(alt),
            '_isPrimary': false,
            '_reason': _asText(alt['reason']),
          });
        }
      }

      if (rawItems.isEmpty) return [];

      // 혹시 누락된 상세 필드가 있으면 DB 카탈로그에서 보완
      final needsCatalog = rawItems.any((row) =>
          _first(row, ['title', 'name']) == null ||
          _first(row, ['durationMinutes', 'duration_minutes']) == null ||
          _first(row, ['description']) == null ||
          _first(row, ['instructions', 'steps']) == null);

      final Map<int, Map<String, dynamic>> catalog = needsCatalog
          ? await _fetchCatalog(headers)
          : <int, Map<String, dynamic>>{};

      return rawItems.map((item) {
        final exerciseId =
            _asInt(_first(item, ['exerciseId', 'exercise_id', 'id']));
        if (exerciseId == null || exerciseId <= 0) {
          throw const ExerciseApiException('추천 결과에 exerciseId가 없습니다.');
        }

        final fromDb = catalog[exerciseId] ?? <String, dynamic>{};
        final merged = {...fromDb, ...item};
        final title = _asText(_first(merged, ['title', 'name']));
        final minutes =
            _asInt(_first(merged, ['durationMinutes', 'duration_minutes'])) ??
                5;
        final isPrimary = item['_isPrimary'] == true;
        final reason = _asText(item['_reason']);
        final instructions = _first(merged, ['instructions', 'steps']);
        final category = _asText(_first(merged, ['category']));
        final intensity = _asText(_first(merged, ['intensity']));

        return ExerciseData(
          exerciseId: exerciseId,
          recommendationId: isPrimary ? recommendationId : null,
          symptomLogId: symptomLogId,
          isPrimaryRecommendation: isPrimary,
          source: source.isEmpty ? null : source,
          reason: reason.isEmpty ? null : reason,
          title: title,
          durationMinutes: minutes,
          duration: '$minutes분',
          difficulty: _difficultyName(intensity),
          category: _categoryName(category),
          description: _asText(_first(merged, ['description'])),
          steps: _parseSteps(instructions),
          repeat: '',
        );
      }).toList(growable: false);
    } on TimeoutException {
      throw const ExerciseApiException(
          '서버 응답 시간이 초과됐습니다. 백엔드 실행 상태를 확인해 주세요.');
    } on ApiException catch (e) {
      throw ExerciseApiException(e.message);
    } on ExerciseApiException {
      rethrow;
    } on FormatException catch (e) {
      throw ExerciseApiException('서버 응답을 해석하지 못했습니다: ${e.message}');
    } catch (e) {
      throw ExerciseApiException(
        '서버에 연결할 수 없습니다. 백엔드 실행 상태를 확인해 주세요. ($e)',
      );
    }
  }

  static Future<Map<int, Map<String, dynamic>>> _fetchCatalog(
    Map<String, String> headers,
  ) async {
    final response = await http
        .get(Uri.parse('$_baseUrl/api/exercises'), headers: headers)
        .timeout(const Duration(seconds: 15));
    _checkStatus(response, '운동 정보 조회');
    final decoded = _parseJson(response.body);
    if (decoded is! List) {
      throw const ExerciseApiException('/api/exercises가 JSON 배열을 반환하지 않습니다.');
    }
    final catalog = <int, Map<String, dynamic>>{};
    for (final raw in decoded) {
      if (raw is Map) {
        final exercise = Map<String, dynamic>.from(raw);
        final id = _asInt(_first(exercise, ['exercise_id', 'exerciseId']));
        if (id != null) catalog[id] = exercise;
      }
    }
    return catalog;
  }

  static void _checkStatus(http.Response response, String name) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    final body = _parseJsonSafe(response.body);
    final message =
        body is Map ? _asText(body['message'] ?? body['error']) : '';
    throw ExerciseApiException(
      message.isNotEmpty
          ? message
          : '$name 실패 (HTTP ${response.statusCode})',
    );
  }

  static dynamic _parseJson(String body) => jsonDecode(body);

  static dynamic _parseJsonSafe(String body) {
    try {
      return jsonDecode(body);
    } catch (_) {
      return null;
    }
  }

  static dynamic _first(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      if (map.containsKey(key) && map[key] != null) return map[key];
    }
    return null;
  }

  static int? _asInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  static String _asText(dynamic value) => value?.toString().trim() ?? '';

  static List<String> _parseSteps(dynamic instructions) {
    if (instructions is List) {
      return instructions.map(_asText).where((s) => s.isNotEmpty).toList();
    }
    final text = _asText(instructions);
    if (text.isEmpty) return [];
    return text
        .split(RegExp(r'\s*(?:→|->|\n)\s*'))
        .map((step) => step.trim())
        .where((step) => step.isNotEmpty)
        .toList();
  }

  static String _difficultyName(String name) {
    switch (name.toUpperCase()) {
      case 'LOW':
        return '낮음';
      case 'MEDIUM':
        return '보통';
      case 'HIGH':
        return '높음';
      default:
        return name;
    }
  }

  static String _categoryName(String name) {
    switch (name.toUpperCase()) {
      case 'BREATHING':
        return '호흡';
      case 'STRETCHING':
        return '스트레칭';
      case 'WALKING':
        return '걷기';
      case 'STRENGTH':
        return '근력';
      case 'CARDIO':
        return '유산소';
      case 'MINDFULNESS':
        return '명상';
      case 'YOGA':
        return '요가';
      default:
        return name;
    }
  }
}

class ExerciseApiException implements Exception {
  final String message;
  const ExerciseApiException(this.message);

  @override
  String toString() => message;
}
