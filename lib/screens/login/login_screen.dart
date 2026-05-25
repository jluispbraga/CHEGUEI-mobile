import 'package:flutter/material.dart';
import '../../app_config.dart';
import '../../services/api_service.dart';
import '../../services/session_service.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/primary_button.dart';
import '../home/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _formKey     = GlobalKey<FormState>();
  final _userCtrl    = TextEditingController();
  final _passCtrl    = TextEditingController();
  bool _obscure      = true;
  bool _loading      = false;
  String? _error;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });

    try {
      final employee = await ApiService.employeeLogin(
        username: _userCtrl.text.trim(),
        password: _passCtrl.text,
      );
      await SessionService.saveEmployee(employee);
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomeScreen(employee: employee)),
        );
      }
    } on ApiException catch (e) {
      setState(() { _error = e.message; });
    } catch (_) {
      setState(() { _error = 'Erro de conexão. Verifique a rede.'; });
    } finally {
      if (mounted) setState(() { _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [kColorPrimary, kColorPrimaryDark, kColorPrimaryDeep],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: Column(
              children: [
                // ── Logo ──────────────────────────────────────────────
                Expanded(
                  flex: 3,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
                        ),
                        child: const Icon(Icons.access_time_rounded, size: 38, color: Colors.white),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'CHEGUEI',
                        style: TextStyle(
                          fontFamily: kFontFamily,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Controle de Jornada',
                        style: TextStyle(
                          fontFamily: kFontFamily,
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.75),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                // ── Card ──────────────────────────────────────────────
                Expanded(
                  flex: 5,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                    ),
                    child: SingleChildScrollView(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Boas-vindas!',
                              style: TextStyle(
                                fontFamily: kFontFamily,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: kColorTextPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Faça login para registrar seu ponto.',
                              style: TextStyle(
                                fontFamily: kFontFamily,
                                fontSize: 14,
                                color: kColorTextSecond,
                              ),
                            ),
                            const SizedBox(height: 28),
                            AppTextField(
                              label: 'Usuário',
                              controller: _userCtrl,
                              hint: 'Digite seu usuário',
                              keyboardType: TextInputType.text,
                              prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
                              validator: (v) => (v == null || v.isEmpty) ? 'Campo obrigatório' : null,
                            ),
                            const SizedBox(height: 16),
                            AppTextField(
                              label: 'Senha',
                              controller: _passCtrl,
                              hint: 'Digite sua senha',
                              obscure: _obscure,
                              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                  size: 20,
                                ),
                                onPressed: () => setState(() => _obscure = !_obscure),
                              ),
                              validator: (v) => (v == null || v.isEmpty) ? 'Campo obrigatório' : null,
                            ),
                            if (_error != null) ...[
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: kColorError.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: kColorError.withOpacity(0.3)),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.error_outline_rounded, size: 18, color: kColorError),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _error!,
                                        style: TextStyle(
                                          fontFamily: kFontFamily,
                                          fontSize: 13,
                                          color: kColorError,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 28),
                            PrimaryButton(
                              label: 'Entrar',
                              onTap: _loading ? null : _submit,
                              loading: _loading,
                              icon: Icons.arrow_forward_rounded,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
