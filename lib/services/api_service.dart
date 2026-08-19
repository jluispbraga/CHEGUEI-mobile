import 'dart:convert';
import 'package:http/http.dart' as http;
import '../app_config.dart';
import '../models/employee.dart';
import '../models/employee_beat.dart';
import '../models/journey_record.dart';
import '../models/paginated_result.dart';

import '../services/session_service.dart';

class ApiService {
  static Future<Map<String, String>> _getHeaders() async {
    final token = await SessionService.getToken();
    print('DEBUG TOKEN: $token');
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Token $token',
    };
  }

  static Future<Employee> employeeLogin({required String username, required String password}) async {
    final response = await http.post(Uri.parse(kEmployeeLoginUrl), headers: {'Content-Type': 'application/json'}, body: jsonEncode({'username': username, 'password': password}));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final employee = Employee.fromJson(data);
      if (data['token'] != null) await SessionService.saveEmployee(employee, token: data['token']);
      return employee;
    }
    throw ApiException(jsonDecode(response.body)['error'] ?? 'Erro', response.statusCode);
  }
  static Future<Map<String, dynamic>> registerBeat({double? latitude, double? longitude}) async {
    final body = <String, dynamic>{};
    if (latitude != null) { body['latitude'] = latitude; body['longitude'] = longitude; }
    final headers = await _getHeaders();
    final response = await http.post(Uri.parse(kBeatUrl), headers: headers, body: jsonEncode(body));
    if (response.statusCode == 200) return jsonDecode(response.body) as Map<String, dynamic>;
    throw ApiException(jsonDecode(response.body)['error'] ?? 'Erro', response.statusCode);
  }
  static Future<List<EmployeeBeat>> fetchTodayBeats({required int employeeId, required String date}) async {
    final uri = Uri.parse(kEmployeeBeatUrl).replace(queryParameters: {'employee_id': employeeId.toString(), 'date': date, 'expand': 'beat', 'limit': '50'});
    final headers = await _getHeaders();
    final response = await http.get(uri, headers: headers);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
    if (data is! Map<String, dynamic>) return null;
      final results = (data['results'] as List? ?? data as List);
      return results.map((e) => EmployeeBeat.fromJson(e)).toList();
    }
    throw ApiException('Erro', response.statusCode);
  }
  static Future<PaginatedResult<JourneyRecord>> fetchJourneyRecords({required int employeeId, String? startDate, String? endDate, int limit = 31}) async {
    final params = <String, String>{'employee_id': employeeId.toString(), 'limit': limit.toString()};
    if (startDate != null) params['start_date'] = startDate;
    if (endDate != null) params['end_date'] = endDate;
    final uri = Uri.parse(kJourneyRecordUrl).replace(queryParameters: params);
    final headers = await _getHeaders();
    final response = await http.get(uri, headers: headers);
    if (response.statusCode == 200) return PaginatedResult.fromJson(jsonDecode(response.body), (item) => JourneyRecord.fromJson(item));
    throw ApiException('Erro', response.statusCode);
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
