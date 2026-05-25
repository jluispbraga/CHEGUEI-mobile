import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'app_config.dart';
import 'services/session_service.dart';
import 'screens/login/login_screen.dart';
import 'screens/home/home_screen.dart';
import 'models/employee.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR', null);
  final employee = await SessionService.getEmployee();
  runApp(MyApp(initialEmployee: employee));
}

class MyApp extends StatelessWidget {
  final Employee? initialEmployee;
  const MyApp({super.key, this.initialEmployee});
  @override Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CHEGUEI Ponto',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: initialEmployee != null ? HomeScreen(employee: initialEmployee!) : const LoginScreen(),
    );
  }
}
