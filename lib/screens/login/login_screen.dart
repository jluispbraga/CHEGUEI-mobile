import 'package:flutter/material.dart';
import '../../app_config.dart';
import '../../services/api_service.dart';
import '../../services/session_service.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';
import '../home/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>(); final _userCtrl = TextEditingController(); final _passCtrl = TextEditingController();
  bool _obscure = true; bool _loading = false; String? _error;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    try {
      final employee = await ApiService.employeeLogin(username: _userCtrl.text.trim(), password: _passCtrl.text);
      await SessionService.saveEmployee(employee);
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomeScreen(employee: employee)));
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(colors: [kColorPrimary, kColorPrimaryDark, kColorPrimaryDeep])),
        child: SafeArea(child: Column(children: [
          Expanded(flex: 3, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(width: 72, height: 72, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), shape: BoxShape.circle, border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1.5)), child: const Icon(Icons.access_time_rounded, size: 38, color: Colors.white)),
            const SizedBox(height: 16), const Text('CHEGUEI', style: TextStyle(fontFamily: kFontFamily, fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white)),
            Text('Controle de Jornada', style: TextStyle(fontFamily: kFontFamily, fontSize: 14, color: Colors.white.withValues(alpha: 0.75))),
          ])),
          Expanded(flex: 5, child: Container(padding: const EdgeInsets.fromLTRB(24, 32, 24, 24), decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
            child: SingleChildScrollView(child: Form(key: _formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Boas-vindas!', style: TextStyle(fontFamily: kFontFamily, fontSize: 22, fontWeight: FontWeight.w800, color: kColorTextPrimary)),
              const Text('Faça login para registrar seu ponto.', style: TextStyle(fontFamily: kFontFamily, fontSize: 14, color: kColorTextSecond)),
              const SizedBox(height: 28),
              AppTextField(label: 'Usuário', controller: _userCtrl, hint: 'Digite seu usuário', prefixIcon: const Icon(Icons.person_outline_rounded, size: 20), validator: (v) => (v == null || v.isEmpty) ? 'Campo obrigatório' : null),
              const SizedBox(height: 16),
              AppTextField(label: 'Senha', controller: _passCtrl, obscure: _obscure, prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20), suffixIcon: IconButton(icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 20), onPressed: () => setState(() => _obscure = !_obscure)), validator: (v) => (v == null || v.isEmpty) ? 'Campo obrigatório' : null),
              if (_error != null) Padding(padding: const EdgeInsets.only(top: 16), child: Text(_error!, style: const TextStyle(color: kColorError))),
              const SizedBox(height: 28),
              PrimaryButton(label: 'Entrar', onTap: _loading ? null : _submit, loading: _loading, icon: Icons.arrow_forward_rounded),
            ]))))),
        ])),
      ),
    );
  }
}
