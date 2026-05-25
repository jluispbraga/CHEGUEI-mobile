import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/employee.dart';

class SessionService {
  static const _storage = FlutterSecureStorage();

  static Future<void> saveEmployee(Employee employee) async {
    await _storage.write(key: 'employee', value: jsonEncode(employee.toJson()));
  }

  static Future<Employee?> getEmployee() async {
    final raw = await _storage.read(key: 'employee');
    if (raw == null) return null;
    return Employee.fromJson(jsonDecode(raw));
  }

  static Future<void> clear() async {
    await _storage.deleteAll();
  }

  static Future<bool> isLoggedIn() async {
    final raw = await _storage.read(key: 'employee');
    return raw != null;
  }
}
