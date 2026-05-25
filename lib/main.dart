import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'app_config.dart';
import 'services/session_service.dart';
import 'screens/login/login_screen.dart';
import 'screens/home/home_screen.dart';
import 'models/employee.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize date formatting for pt_BR
  await initializeDateFormatting('pt_BR', null);

  // Check if user is already logged in
  final employee = await SessionService.getEmployee();

  runApp(MyApp(initialEmployee: employee));
}
