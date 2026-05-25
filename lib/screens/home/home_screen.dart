import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import '../../app_config.dart';
import '../../models/employee.dart';
import '../../models/employee_beat.dart';
import '../../models/journey_record.dart';
import '../../services/api_service.dart';
import '../../services/session_service.dart';
import '../../widgets/beat_timeline_item.dart';
import '../../widgets/primary_button.dart';
import '../login/login_screen.dart';
import 'mirror_tab.dart';

class HomeScreen extends StatefulWidget {
  final Employee employee;
  const HomeScreen({super.key, required this.employee});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  // Marcar ponto state
  List<EmployeeBeat> _todayBeats = [];
  JourneyRecord? _todayRecord;
  bool _loadingData = true;
  bool _registering = false;
  String? _beatMessage;
  bool _beatSuccess = false;

  late DateTime _now;
  late final Stream<DateTime> _clockStream;

  @override
  void initState() {
    super.initState();
    _tabCtrl   = TabController(length: 2, vsync: this);
    _now       = DateTime.now();
    _clockStream = Stream.periodic(
      const Duration(seconds: 1),
      (_) => DateTime.now(),
    ).asBroadcastStream();
    _loadToday();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  // ── Data loading ─────────────────────────────────────────────────────────
  Future<void> _loadToday() async {
    setState(() => _loadingData = true);
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    try {
      final results = await Future.wait([
        ApiService.fetchTodayBeats(employeeId: widget.employee.id, date: today),
        ApiService.fetchTodayRecord(employeeId: widget.employee.id, date: today),
      ]);
      if (mounted) {
        setState(() {
          _todayBeats  = results[0] as List<EmployeeBeat>;
          _todayRecord = results[1] as JourneyRecord?;
          _loadingData = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingData = false);
    }
  }

  // ── Beat registration ────────────────────────────────────────────────────
  Future<void> _registerBeat() async {
    if (_registering) return;
    setState(() { _registering = true; _beatMessage = null; });

    double? lat, lng;
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (serviceEnabled) {
        LocationPermission perm = await Geolocator.checkPermission();
        if (perm == LocationPermission.denied) {
          perm = await Geolocator.requestPermission();
        }
        if (perm == LocationPermission.whileInUse || perm == LocationPermission.always) {
          final pos = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high,
          ).timeout(const Duration(seconds: 8));
          lat = pos.latitude;
          lng = pos.longitude;
        }
      }
    } catch (_) { /* Sem localização — continua sem */ }

    try {
      final result = await ApiService.registerBeat(
        username:  widget.employee.username,
        latitude:  lat,
        longitude: lng,
      );
      final label = result['beat_type_label'] as String? ?? 'Ponto';
      final time  = (result['record']?['created_at'] as String? ?? '').substring(11, 16);
      setState(() {
        _beatMessage = '✓ $label registrada às $time';
        _beatSuccess = true;
      });
      await _loadToday();
    } on ApiException catch (e) {
      setState(() { _beatMessage = e.message; _beatSuccess = false; });
    } catch (_) {
      setState(() { _beatMessage = 'Erro de conexão.'; _beatSuccess = false; });
    } finally {
      if (mounted) setState(() => _registering = false);
    }
  }

  // ── Logout ───────────────────────────────────────────────────────────────
  Future<void> _logout() async {
    await SessionService.clear();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (_) => false,
      );
    }
  }

  // ── Helpers ──────────────────────────────────────────────────────────────
  bool get _hasPendingPair {
    if (_todayBeats.isEmpty) return false;
    return _todayBeats.last.isEntry;
  }

  String get _nextBeatLabel {
    if (_todayBeats.isEmpty) return 'Registrar Entrada';
    return _todayBeats.last.isEntry ? 'Registrar Saída' : 'Registrar Entrada';
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Controle de Jornada'),
        leading: Padding(
          padding: const EdgeInsets.all(10),
          child: CircleAvatar(
            backgroundColor: kColorPrimary,
            child: Text(
              widget.employee.name.isNotEmpty ? widget.employee.name[0].toUpperCase() : '?',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16),
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Sair',
            onPressed: _logout,
          ),
        ],
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: kColorPrimary,
          labelColor: kColorPrimary,
          unselectedLabelColor: kColorTextSecond,
          labelStyle: const TextStyle(fontFamily: kFontFamily, fontWeight: FontWeight.w700, fontSize: 14),
          tabs: const [
            Tab(text: 'Marcar ponto'),
            Tab(text: 'Espelho de ponto'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _buildMarkTab(),
          MirrorTab(employee: widget.employee),
        ],
      ),
    );
  }

  // ── Marcar ponto tab ─────────────────────────────────────────────────────
  Widget _buildMarkTab() {
    return Column(
      children: [
        Expanded(
          child: _loadingData
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _loadToday,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                    children: [
                      // ── Summary cards ─────────────────────────────────
                      Row(
                        children: [
                          Expanded(child: _clockCard()),
                          const SizedBox(width: 12),
                          Expanded(child: _workedCard()),
                        ],
                      ),
                      const SizedBox(height: 14),
                      // ── Employee banner ───────────────────────────────
                      _employeeBanner(),
                      const SizedBox(height: 14),
                      // ── Beat message ──────────────────────────────────
                      if (_beatMessage != null) _beatMessageBanner(),
                      // ── Timeline ──────────────────────────────────────
                      if (_todayBeats.isEmpty)
                        _emptyTimeline()
                      else
                        ..._todayBeats.asMap().entries.map((e) => BeatTimelineItem(
                              beat: e.value,
                              isLast: e.key == _todayBeats.length - 1 && !_hasPendingPair,
                            )),
                      if (_hasPendingPair) _pendingPairCard(),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
        ),
        // ── Fixed bottom beat button ────────────────────────────────────
        _beatFooter(),
      ],
    );
  }

  Widget _clockCard() => StreamBuilder<DateTime>(
    stream: _clockStream,
    initialData: _now,
    builder: (_, snap) {
      final t = snap.data ?? DateTime.now();
      return _card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(width: 8, height: 8,
                  decoration: const BoxDecoration(color: kColorPrimary, shape: BoxShape.circle)),
                const SizedBox(width: 8),
                Text(
                  DateFormat('HH:mm:ss').format(t),
                  style: const TextStyle(
                    fontFamily: kFontFamily, fontSize: 22, fontWeight: FontWeight.w800, color: kColorTextPrimary),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat("EEEE, d 'de' MMMM", 'pt_BR').format(t),
              style: const TextStyle(fontFamily: kFontFamily, fontSize: 11, color: kColorTextSecond),
            ),
          ],
        ),
      );
    },
  );

  Widget _workedCard() => _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.schedule_rounded, size: 18, color: kColorPrimary),
            const SizedBox(width: 8),
            Text(
              _todayRecord?.workedDisplay ?? '--:--',
              style: const TextStyle(
                fontFamily: kFontFamily, fontSize: 20, fontWeight: FontWeight.w800, color: kColorTextPrimary),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text('Horas trabalhadas\nhoje',
          style: TextStyle(fontFamily: kFontFamily, fontSize: 11, color: kColorTextSecond)),
      ],
    ),
  );

  Widget _card({required Widget child}) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 3))],
    ),
    child: child,
  );

  Widget _employeeBanner() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: kColorPrimary.withOpacity(0.08),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        const Icon(Icons.person_outline_rounded, size: 16, color: kColorPrimary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '${widget.employee.name}  •  ${widget.employee.enterprise ?? ''}',
            style: const TextStyle(
              fontFamily: kFontFamily, fontSize: 13, fontWeight: FontWeight.w600, color: kColorPrimary),
          ),
        ),
      ],
    ),
  );

  Widget _beatMessageBanner() => Container(
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: (_beatSuccess ? kColorSuccess : kColorError).withOpacity(0.08),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: (_beatSuccess ? kColorSuccess : kColorError).withOpacity(0.3)),
    ),
    child: Text(
      _beatMessage!,
      style: TextStyle(
        fontFamily: kFontFamily, fontSize: 13, fontWeight: FontWeight.w600,
        color: _beatSuccess ? kColorSuccess : kColorError),
    ),
  );

  Widget _emptyTimeline() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Center(
      child: Column(
        children: [
          Icon(Icons.schedule_outlined, size: 48, color: Colors.grey.shade300),
          const SizedBox(height: 10),
          Text('Nenhum ponto registrado hoje.',
            style: TextStyle(fontFamily: kFontFamily, fontSize: 14, color: Colors.grey.shade400)),
        ],
      ),
    ),
  );

  Widget _pendingPairCard() => Container(
    margin: const EdgeInsets.only(top: 8),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
    ),
    child: Row(
      children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
          child: const Icon(Icons.info_outline_rounded, size: 18, color: kColorTextSecond),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Text(
            'Seu par está incompleto.\nLembre-se de marcar o ponto!',
            style: TextStyle(fontFamily: kFontFamily, fontSize: 13, color: kColorTextSecond),
          ),
        ),
      ],
    ),
  );

  Widget _beatFooter() => Container(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
    decoration: BoxDecoration(
      color: kColorSurface,
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, -4))],
    ),
    child: PrimaryButton(
      label: _registering ? 'Buscando localização...' : _nextBeatLabel,
      loading: _registering,
      icon: _registering ? null : Icons.check_circle_outline_rounded,
      onTap: _registering ? null : _registerBeat,
    ),
  );
}
