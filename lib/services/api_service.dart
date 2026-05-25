import 'dart:convert';
import 'package:http/http.dart' as http;
import '../app_config.dart';
import '../models/employee.dart';
import '../models/employee_beat.dart';
import '../models/journey_record.dart';
import '../models/paginated_result.dart';

class ApiService {
  // ── Auth ──────────────────────────────────────────────────────────────────
  static Future<Employee> employeeLogin({
    required String username,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse(kEmployeeLoginUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );
    if (response.statusCode == 200) {
      return Employee.fromJson(jsonDecode(response.body));
    }
    final error = jsonDecode(response.body)['error'] ?? 'Erro ao fazer login';
    throw ApiException(error, response.statusCode);
  }

  // ── Beat ──────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> registerBeat({
    required String username,
    double? latitude,
    double? longitude,
  }) async {
    final body = <String, dynamic>{'username': username};
    if (latitude != null) {
      body['latitude'] = latitude;
      body['longitude'] = longitude;
    }
    final response = await http.post(
      Uri.parse(kBeatUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    final error = jsonDecode(response.body)['error'] ?? 'Erro ao registrar ponto';
    throw ApiException(error, response.statusCode);
  }

  // ── Employee Beats (today's timeline) ─────────────────────────────────────
  static Future<List<EmployeeBeat>> fetchTodayBeats({
    required int employeeId,
    required String date,
  }) async {
    final uri = Uri.parse(kEmployeeBeatUrl).replace(queryParameters: {
      'employee_id': employeeId.toString(),
      'date': date,
      'expand': 'beat',
      'limit': '50',
    });
    final response = await http.get(uri, headers: {'Content-Type': 'application/json'});
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final results = (data['results'] as List? ?? data as List);
      return results.map((e) => EmployeeBeat.fromJson(e)).toList();
    }
    throw ApiException('Erro ao buscar pontos', response.statusCode);
  }

  // ── Journey Records (mirror / espelho) ─────────────────────────────────────
  static Future<PaginatedResult<JourneyRecord>> fetchJourneyRecords({
    required int employeeId,
    String? startDate,
    String? endDate,
    int limit = 31,
  }) async {
    final params = <String, String>{
      'employee_id': employeeId.toString(),
      'limit': limit.toString(),
    };
    if (startDate != null) params['start_date'] = startDate;
    if (endDate != null) params['end_date'] = endDate;

    final uri = Uri.parse(kJourneyRecordUrl).replace(queryParameters: params);
    final response = await http.get(uri, headers: {'Content-Type': 'application/json'});
    if (response.statusCode == 200) {
      return PaginatedResult.fromJson(
        jsonDecode(response.body),
        (item) => JourneyRecord.fromJson(item),
      );
    }
    throw ApiException('Erro ao buscar espelho', response.statusCode);
  }

  // ── Today's journey record (horas trabalhadas) ─────────────────────────────
  static Future<JourneyRecord?> fetchTodayRecord({
    required int employeeId,
    required String date,
  }) async {
    final records = await fetchJourneyRecords(
      employeeId: employeeId,
      startDate: date,
      endDate: date,
      limit: 1,
    );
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
