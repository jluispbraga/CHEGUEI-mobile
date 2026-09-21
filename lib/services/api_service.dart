import 'dart:convert';
import 'package:http/http.dart' as http;
import '../app_config.dart';
import '../models/employee.dart';
import '../models/employee_beat.dart';
import '../models/journey_record.dart';
import '../models/paginated_result.dart';

import '../services/session_service.dart';

class ApiService {
  // ── Helper ────────────────────────────────────────────────────────────────
  static String extractErrorMessage(http.Response response, String fallback) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map) {
        final error = decoded['error'] ?? decoded['detail'] ?? decoded['message'];
        if (error != null && error.toString().trim().isNotEmpty) {
          return error.toString().trim();
        }
      }
    } catch (_) {
      // Ignora falhas de parse caso a resposta não seja JSON válido (ex: HTML 500/502)
    }
    return fallback;
  }

  static Future<Map<String, String>> _getHeaders() async {
    final token = await SessionService.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Token $token',
    };
  }

  // ── Auth ──────────────────────────────────────────────────────────────────
  static Future<Employee> employeeLogin({required String username, required String password}) async {
    final response = await http.post(
      Uri.parse(kEmployeeLoginUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    ).timeout(const Duration(seconds: 15));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final employee = Employee.fromJson(data);
      if (data['token'] != null) await SessionService.saveEmployee(employee, token: data['token']);
      return employee;
    }
    final error = extractErrorMessage(response, 'Erro ao fazer login');
    throw ApiException(error, response.statusCode);
  }

  // ── Beat ──────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> registerBeat({double? latitude, double? longitude}) async {
    final body = <String, dynamic>{};
    if (latitude != null) {
      body['latitude'] = latitude;
      body['longitude'] = longitude;
    }
    final headers = await _getHeaders();
    final response = await http
        .post(Uri.parse(kBeatUrl), headers: headers, body: jsonEncode(body))
        .timeout(const Duration(seconds: 15));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is Map<String, dynamic>) return data;
      throw const ApiException('Resposta inválida do servidor', 200);
    }
    final error = extractErrorMessage(response, 'Erro ao registrar ponto');
    throw ApiException(error, response.statusCode);
  }

  // ── Employee Beats (today's timeline) ─────────────────────────────────────
  static Future<List<EmployeeBeat>> fetchTodayBeats({required int employeeId, required String date}) async {
    final uri = Uri.parse(kEmployeeBeatUrl).replace(queryParameters: {
      'employee_id': employeeId.toString(),
      'date': date,
      'expand': 'beat',
      'limit': '50',
    });
    final headers = await _getHeaders();
    final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 15));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List rawList;
      if (data is List) {
        rawList = data;
      } else if (data is Map && data['results'] is List) {
        rawList = data['results'] as List;
      } else {
        return <EmployeeBeat>[];
      }
      return rawList
          .whereType<Map>()
          .map((e) => EmployeeBeat.fromJson(e.cast<String, dynamic>()))
          .toList();
    }
    final error = extractErrorMessage(response, 'Erro ao buscar pontos');
    throw ApiException(error, response.statusCode);
  }

  // ── Journey Records (mirror / espelho) ─────────────────────────────────────
  static Future<PaginatedResult<JourneyRecord>> fetchJourneyRecords({required int employeeId, String? startDate, String? endDate, int limit = 31}) async {
    final params = <String, String>{'employee_id': employeeId.toString(), 'limit': limit.toString()};
    if (startDate != null) params['start_date'] = startDate;
    if (endDate != null) params['end_date'] = endDate;
    final uri = Uri.parse(kJourneyRecordUrl).replace(queryParameters: params);
    final headers = await _getHeaders();
    final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 15));
    if (response.statusCode == 200) return PaginatedResult.fromJson(jsonDecode(response.body), (item) => JourneyRecord.fromJson(item));
    final error = extractErrorMessage(response, 'Erro ao buscar espelho');
    throw ApiException(error, response.statusCode);
  }

  static Future<JourneyRecord?> fetchTodayRecord({required int employeeId, required String date}) async {
    final records = await fetchJourneyRecords(employeeId: employeeId, startDate: date, endDate: date, limit: 1);
    return records.results.isNotEmpty ? records.results.first : null;
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  const ApiException(this.message, this.statusCode);
  @override
  String toString() => message;
}
