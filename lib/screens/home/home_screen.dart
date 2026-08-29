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
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl; List<EmployeeBeat> _todayBeats = []; JourneyRecord? _todayRecord;
  bool _loadingData = true; bool _registering = false; String? _beatMessage; bool _beatSuccess = false;

  @override void initState() { super.initState(); _tabCtrl = TabController(length: 2, vsync: this); _loadToday(); }

  Future<void> _loadToday() async {
    setState(() => _loadingData = true);
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    try {
      final results = await Future.wait(
        [
          ApiService.fetchTodayBeats(employeeId: widget.employee.id, date: today),
          ApiService.fetchTodayRecord(employeeId: widget.employee.id, date: today),
        ],
      );
      if (mounted) {
        setState(() {
          _todayBeats  = results[0] as List<EmployeeBeat>;
          _todayRecord = results[1] as JourneyRecord?;
          _loadingData = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loadingData = false);
      }
    }
  }

  Future<void> _registerBeat() async {
    if (_registering) return;
    if (!mounted) return;
    setState(() { _registering = true; _beatMessage = null; });
    double? lat, lng;
    try {
      if (await Geolocator.isLocationServiceEnabled()) {
        LocationPermission perm = await Geolocator.checkPermission();
        if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
        if (perm == LocationPermission.whileInUse || perm == LocationPermission.always) {
          final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high).timeout(const Duration(seconds: 5));
          lat = pos.latitude; lng = pos.longitude;
        }
      }
    } catch (_) {}
    try {
      final result = await ApiService.registerBeat(latitude: lat, longitude: lng);
      setState(() {
        _beatMessage = '✓ ${result['beat_type_label']} registrada';
        _beatSuccess = true;
      });
      await _loadToday();
    } catch (e) {
      setState(() {
        _beatMessage = e.toString();
        _beatSuccess = false;
      });
    } finally {
      if (mounted) setState(() => _registering = false);
    }
  }

  Future<void> _logout() async { await SessionService.clear(); if (mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false); }
  bool get _hasPendingPair => _todayBeats.isNotEmpty && _todayBeats.first.isEntry;
  String get _nextBeatLabel => _todayBeats.isEmpty ? 'Registrar Entrada' : (_todayBeats.first.isEntry ? 'Registrar Saída' : 'Registrar Entrada');

  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Controle de Jornada'),
        leading: Padding(padding: const EdgeInsets.all(10), child: CircleAvatar(backgroundColor: kColorPrimary, child: Text(widget.employee.name.isNotEmpty ? widget.employee.name[0].toUpperCase() : '?', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)))),
        actions: [IconButton(icon: const Icon(Icons.logout_rounded), onPressed: _logout)],
        bottom: TabBar(controller: _tabCtrl, indicatorColor: kColorPrimary, labelColor: kColorPrimary, unselectedLabelColor: kColorTextSecond, tabs: const [Tab(text: 'Marcar ponto'), Tab(text: 'Espelho')])),
      body: TabBarView(controller: _tabCtrl, children: [_buildMarkTab(), MirrorTab(employee: widget.employee)]),
    );
  }

  String _calculateWorkedHours() {
    if (_todayBeats.isEmpty) return '--:--';
    Duration total = Duration.zero;
    DateTime? lastEntry;
    final sortedBeats = List<EmployeeBeat>.from(_todayBeats)..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    for (var b in sortedBeats) {
      if (b.isEntry) {
        lastEntry = b.createdAt;
      } else if (lastEntry != null) {
        total += b.createdAt.difference(lastEntry);
        lastEntry = null;
      }
    }
    if (lastEntry != null) {
      total += DateTime.now().difference(lastEntry);
    }
    final hours = total.inHours.toString().padLeft(2, '0');
    final minutes = (total.inMinutes % 60).toString().padLeft(2, '0');
    return '$hours:$minutes';
  }

  Widget _buildMarkTab() {
    return Column(children: [
      Expanded(child: _loadingData ? const Center(child: CircularProgressIndicator()) : RefreshIndicator(onRefresh: _loadToday, child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 100), children: [
        if (_beatMessage != null) Container(padding: const EdgeInsets.all(12), margin: const EdgeInsets.only(bottom: 12), color: _beatSuccess ? kColorSuccess.withValues(alpha: 0.1) : kColorError.withValues(alpha: 0.1), child: Text(_beatMessage!, style: TextStyle(color: _beatSuccess ? kColorSuccess : kColorError))),
        Text('Horas hoje: ${_todayRecord?.workedMinutes != null ? _todayRecord!.workedDisplay : _calculateWorkedHours()}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        if (_todayBeats.isEmpty) const Text('Nenhum ponto hoje') else ..._todayBeats.asMap().entries.map((e) => BeatTimelineItem(beat: e.value, isLast: e.key == _todayBeats.length - 1 && !_hasPendingPair)),
      ]))),
      Container(padding: const EdgeInsets.all(16), child: PrimaryButton(label: _registering ? 'Buscando localização...' : _nextBeatLabel, loading: _registering, onTap: _registering ? null : _registerBeat)),
    ]);
  }
}
