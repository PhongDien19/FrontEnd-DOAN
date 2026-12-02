import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

typedef JsonMap = Map<String, dynamic>;
typedef HeaderMap = Map<String, String>;
typedef JsonList = List<JsonMap>;

class ApiService {
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static const String baseUrl = _envBaseUrl != ''
      ? _envBaseUrl
      : (kIsWeb ? 'http://localhost:5000/api' : 'http://192.168.1.2:5000/api');

  static String? currentUserId;
  static String? authToken;

  static String generateSessionId(String prefix) {
    final rand = DateTime.now().millisecondsSinceEpoch.toString().substring(8);
    return '${prefix}_$rand';
  }

  static const Duration _defaultTimeout = Duration(seconds: 35);
  static const Duration _aiTimeout = Duration(seconds: 120);

  static HeaderMap get _headers {
    final headers = <String, String>{
      'Content-Type': 'application/json; charset=utf-8',
    };
    if (currentUserId != null) {
      headers['x-user-id'] = currentUserId!;
    }
    if (authToken != null && authToken!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $authToken';
    }
    return headers;
  }

  static JsonMap _safeParseResponse(http.Response response) {
    try {
      final parsed = jsonDecode(response.body);
      if (parsed is JsonMap) {
        if (parsed['success'] == false && response.statusCode >= 400) {
          return {
            ...parsed,
            'statusCode': response.statusCode,
            'errorMessage':
                parsed['errorMessage'] ??
                parsed['message'] ??
                'Máy chủ trả về lỗi (${response.statusCode})',
          };
        }
        return parsed;
      }
      return {'success': true, 'data': parsed};
    } catch (e) {
      return {
        'success': false,
        'message': 'Invalid JSON from server',
        'errorMessage':
            'Phản hồi từ máy chủ không hợp lệ (HTTP ${response.statusCode})',
        'raw': response.body,
        'statusCode': response.statusCode,
      };
    }
  }

  // --- 1. AUTHENTICATION ---

  static Future<http.Response> _postAuth(String action, JsonMap body) async {
    const headers = {'Content-Type': 'application/json; charset=utf-8'};
    final payload = jsonEncode(body);

    var response = await http
        .post(
          Uri.parse('$baseUrl/auth/$action'),
          headers: headers,
          body: payload,
        )
        .timeout(_defaultTimeout);

    if (response.statusCode == 404) {
      response = await http
          .post(Uri.parse('$baseUrl/$action'), headers: headers, body: payload)
          .timeout(_defaultTimeout);
    }
    return response;
  }

  static Future<JsonMap> login(String email, String password) async {
    try {
      final response = await _postAuth('login', {
        'email': email,
        'password': password,
      });

      final data = _safeParseResponse(response);
      if (response.statusCode == 200 && data['success'] == true) {
        currentUserId = (data['user'] != null
            ? data['user']['id']?.toString()
            : null);
        authToken = data['token']?.toString();
      }
      return data;
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối tới máy chủ: $e'};
    }
  }

  static Future<JsonMap> register(
    String email,
    String password,
    String fullName,
  ) async {
    try {
      final response = await _postAuth('register', {
        'email': email,
        'password': password,
        'fullName': fullName,
      });
      return _safeParseResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Không thể kết nối tới máy chủ: $e'};
    }
  }

  // --- 2. USER PROFILE & HISTORY ---

  static Future<JsonMap> getProfile(String userId) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/profile/$userId'), headers: _headers)
          .timeout(_defaultTimeout);
      return _safeParseResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Lỗi lấy thông tin cá nhân: $e'};
    }
  }

  static Future<JsonMap> updateProfile(
    String userId,
    JsonMap profileData,
  ) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl/profile/$userId'),
            headers: _headers,
            body: jsonEncode(profileData),
          )
          .timeout(_defaultTimeout);
      return _safeParseResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Lỗi cập nhật thông tin cá nhân: $e',
      };
    }
  }

  static Future<JsonMap> getHistory(String userId) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/assessment/history/$userId'),
            headers: _headers,
          )
          .timeout(_defaultTimeout);
      return _safeParseResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Lỗi lấy lịch sử: $e'};
    }
  }

  static Future<JsonMap> startAssessment({
    required String flow,
    required String audience,
    required String preferredRegion,
    String? userId,
    String? targetMajorId,
    int? certaintyLevel,
    String? targetReason,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/assessment/start'),
            headers: _headers,
            body: jsonEncode({
              'flow': flow,
              'audience': audience,
              'preferredRegion': preferredRegion,
              if (userId != null) 'userId': userId,
              if (targetMajorId != null) 'targetMajorId': targetMajorId,
              if (certaintyLevel != null) 'certaintyLevel': certaintyLevel,
              if (targetReason != null && targetReason.isNotEmpty)
                'targetReason': targetReason,
            }),
          )
          .timeout(_defaultTimeout);
      return _safeParseResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Không thể tạo phiên đánh giá: $e'};
    }
  }

  static Future<JsonMap> getAssessmentQuestions(
    String assessmentId,
    String section,
  ) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/assessment/$assessmentId/section/$section'),
            headers: _headers,
          )
          .timeout(_defaultTimeout);
      return _safeParseResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Không thể tải câu hỏi: $e'};
    }
  }

  static Future<JsonMap> submitAssessmentSection({
    required String assessmentId,
    required String sectionType,
    required JsonList answers,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/assessment/$assessmentId/submit-section'),
            headers: _headers,
            body: jsonEncode({'sectionType': sectionType, 'answers': answers}),
          )
          .timeout(_defaultTimeout);
      return _safeParseResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Không thể gửi câu trả lời: $e'};
    }
  }

  static Future<JsonMap> getAssessmentResult(String assessmentId) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/assessment/$assessmentId/result'),
            headers: _headers,
          )
          .timeout(_aiTimeout);
      return _safeParseResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Không thể tải kết quả: $e'};
    }
  }

  static Future<JsonMap> submitAssessmentTrustCheck({
    required String assessmentId,
    required int trustScore,
    required String feedbackText,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/assessment/$assessmentId/trust-check'),
            headers: _headers,
            body: jsonEncode({
              'trustScore': trustScore,
              'isTrusted': trustScore >= 3,
              'section': 'overall',
              'disagreeReasons': <String>[],
              'feedbackText': feedbackText,
            }),
          )
          .timeout(_defaultTimeout);
      return _safeParseResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Không thể gửi phản hồi: $e'};
    }
  }

  static Future<JsonMap> getMajors() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/majors'), headers: _headers)
          .timeout(_defaultTimeout);
      return _safeParseResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Không thể tải danh sách ngành: $e'};
    }
  }

  // --- 3. AI CHAT & CONSULT ---

  static Future<JsonMap> askChatbot(String question) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/ai/ask'),
            headers: _headers,
            body: jsonEncode({'question': question}),
          )
          .timeout(_aiTimeout);
      return _safeParseResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Lỗi kết nối chat: $e'};
    }
  }

  static Future<JsonMap> sendChatMessage(
    String message, {
    JsonMap? context,
  }) async {
    return askChatbot(message);
  }

  // --- 4. TRA CỨU TỪ ĐIỂN NGÀNH NGHỀ ---

  static Future<JsonMap> searchCareer(JsonMap info) async {
    try {
      final keyword = (info['keyword'] ?? info['query'] ?? info['career'] ?? '')
          .toString()
          .trim();
      final category = (info['category'] ?? '').toString().trim();

      final uri = Uri.parse('$baseUrl/careers/explore').replace(
        queryParameters: {
          if (keyword.isNotEmpty) 'search': keyword,
          if (category.isNotEmpty) 'category': category,
          'limit': '30',
        },
      );

      final response = await http
          .get(uri, headers: _headers)
          .timeout(_defaultTimeout);
      return _safeParseResponse(response);
    } catch (e) {
      return {
        'success': false,
        'message': 'Lỗi kết nối tra cứu nghề nghiệp: $e',
      };
    }
  }

  // --- 5. COMPREHENSIVE ASSESSMENT ---

  static Future<JsonMap> getComprehensiveAssessment(
    String userId,
    JsonMap context,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/assessment/comprehensive/$userId'),
            headers: _headers,
            body: jsonEncode(context),
          )
          .timeout(_defaultTimeout);
      return _safeParseResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Lỗi lấy báo cáo tổng hợp: $e'};
    }
  }

  // --- 6. DYNAMIC SURVEY ---

  static Future<JsonMap> initSurvey(
    String mode,
    String? targetCareer, {
    int? age,
    String? education,
    String? location,
    String? hobby,
    JsonMap? academicData,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/survey/init'),
            headers: _headers,
            body: jsonEncode({
              'mode': mode,
              if (targetCareer != null && targetCareer.isNotEmpty)
                'target_career': targetCareer,
              'age': age,
              if (education != null && education.isNotEmpty)
                'education': education,
              if (location != null && location.isNotEmpty) 'location': location,
              if (hobby != null && hobby.isNotEmpty) 'hobby': hobby,
              'academicData': academicData,
            }),
          )
          .timeout(_aiTimeout);
      return _safeParseResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Lỗi khởi tạo khảo sát động: $e'};
    }
  }

  static Future<JsonMap> submitSurvey(
    String sessionId,
    List<int> answers,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/survey/submit'),
            headers: _headers,
            body: jsonEncode({'sessionId': sessionId, 'answers': answers}),
          )
          .timeout(_aiTimeout);
      return _safeParseResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Lỗi nộp kết quả khảo sát: $e'};
    }
  }

  static Future<JsonMap> feedbackSurvey(
    String surveyId,
    int ratingScore,
    String comment,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/survey/feedback'),
            headers: _headers,
            body: jsonEncode({
              'survey_id': surveyId,
              'rating_score': ratingScore,
              'comment': comment,
            }),
          )
          .timeout(_defaultTimeout);
      return _safeParseResponse(response);
    } catch (e) {
      return {'success': false, 'message': 'Lỗi gửi phản hồi: $e'};
    }
  }
}
