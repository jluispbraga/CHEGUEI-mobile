import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/employee.dart';

class SessionService {
  static const _storage = FlutterSecureStorage();
  static Future<void> saveEmployee(Employee employee, {String? token}) async {
    await _storage.write(key: 'employee', value: jsonEncode(employee.toJson()));
    if (token != null) await _storage.write(key: 'token', value: token);
  }
  static Future<Employee?> getEmployee() async {
    final raw = await _storage.read(key: 'employee');
    if (raw == null) return null;
    return Employee.fromJson(jsonDecode(raw));
  }
  static Future<String?> getToken() async => await _storage.read(key: 'token');
  static Future<void> clear() async => await _storage.deleteAll();
}
