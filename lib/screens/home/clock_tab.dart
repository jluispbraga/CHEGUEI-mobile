import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import '../../app_config.dart';
import '../../models/employee.dart';
import '../../models/journey_record.dart';
import '../../models/time_mirror.dart';
import '../../services/api_service.dart';
import '../../utils/time_format.dart';
import '../../widgets/info_card.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/punch_timeline.dart';
import '../../widgets/ticker.dart';

/// Aba "Ponto": relógio, botão de marcação, horas do dia, saldo do mês e marcações de hoje.
class ClockTab extends StatefulWidget {
  final Employee employee;
  /// Incrementado a cada marcação, para o espelho saber que precisa recarregar.
  final ValueNotifier<int> dataVersion;
  final VoidCallback onOpenMirror;
  const ClockTab({super.key, required this.employee, required this.dataVersion, required this.onOpenMirror});
  @override State<ClockTab> createState() => _ClockTabState();
}

class _ClockTabState extends State<ClockTab> with AutomaticKeepAliveClientMixin {
  @override bool get wantKeepAlive => true;

  JourneyRecord? _todayRecord; TimeMirror? _monthMirror;
  bool _loading = true; bool _registering = false; String? _message; bool _messageIsError = false;

  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final now = officialNow();
    final fmt = DateFormat('yyyy-MM-dd');
    final today = fmt.format(now);
    try {
      final results = await Future.wait([
        ApiService.fetchTodayRecord(employeeId: widget.employee.id, date: today),
        ApiService.fetchTimeMirror(employeeId: widget.employee.id, startDate: fmt.format(DateTime(now.year, now.month, 1)), endDate: today),
      ]);
      if (!mounted) return;
      setState(() {
        _todayRecord = results[0] as JourneyRecord?;
        _monthMirror = results[1] as TimeMirror;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() { _loading = false; _message = e.toString(); _messageIsError = true; });
    }
  }

  Future<({double lat, double lng, double accuracy})?> _currentPosition() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
      if (perm != LocationPermission.whileInUse && perm != LocationPermission.always) return null;
      // 10 s: no iPhone o primeiro fix do GPS (e o navegador) pode demorar mais que 5 s.
      final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high).timeout(const Duration(seconds: 10));
      return (lat: pos.latitude, lng: pos.longitude, accuracy: pos.accuracy);
    } catch (_) {
      return null;
    }
  }

  Future<void> _registerBeat() async {
    if (_registering) return;
    setState(() { _registering = true; _message = null; });
    final position = await _currentPosition();
    try {
      final result = await ApiService.registerBeat(latitude: position?.lat, longitude: position?.lng, accuracy: position?.accuracy);
      _message = '${result['beat_type_label']} registrada às ${DateFormat('HH:mm').format(officialNow())}';
      _messageIsError = false;
      widget.dataVersion.value++;
      await _load();
    } catch (e) {
      if (mounted) setState(() { _message = e.toString(); _messageIsError = true; });
    } finally {
      if (mounted) setState(() => _registering = false);
    }
  }

  MirrorDay? get _todayMirror {
    final now = officialNow();
    final days = _monthMirror?.days ?? const <MirrorDay>[];
    for (final d in days) {
      if (d.isToday(now)) return d;
    }
    return null;
  }

  String get _buttonLabel => switch (_todayRecord?.nextPunch ?? PunchType.checkIn) {
    PunchType.checkIn => 'Marcar entrada',
    PunchType.lunchEnd => 'Marcar retorno do almoço',
    _ => 'Marcar saída',
  };

  @override Widget build(BuildContext context) {
    super.build(context);
    if (_loading) return const Center(child: CircularProgressIndicator());
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 32), children: [
        if (_message != null) _MessageBanner(message: _message!, isError: _messageIsError, onClose: () => setState(() => _message = null)),
        _buildClockCard(),
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _buildWorkedTodayCard()),
          const SizedBox(width: 12),
          Expanded(child: _buildBalanceCard()),
        ]),
        const SizedBox(height: 28),
        const Text('Pontos do dia', style: TextStyle(fontFamily: kFontFamily, fontSize: 18, fontWeight: FontWeight.w800, color: kColorPrimary)),
        const SizedBox(height: 4),
        const Text('Marque os pontos do seu dia com apenas um toque.', style: TextStyle(fontFamily: kFontFamily, fontSize: 13, color: kColorTextSecond)),
        const SizedBox(height: 12),
        PunchTimeline(record: _todayRecord),
      ]),
    );
  }

  Widget _buildClockCard() {
    return InfoCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const IconBadge(icon: Icons.schedule_rounded),
      const SizedBox(height: 14),
      Ticker(builder: (_, now) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(DateFormat('HH:mm:ss').format(now), style: const TextStyle(fontFamily: kFontFamily, fontSize: 40, fontWeight: FontWeight.w800, color: kColorTextPrimary, fontFeatures: [FontFeature.tabularFigures()])),
        Text(toBeginningOfSentenceCase(DateFormat("EEEE, d 'de' MMMM 'de' y", 'pt_BR').format(now)), style: const TextStyle(fontFamily: kFontFamily, fontSize: 14, color: kColorTextSecond)),
        const Text('Horário de Brasília', style: TextStyle(fontFamily: kFontFamily, fontSize: 12, color: kColorTextSecond)),
      ])),
      const SizedBox(height: 18),
      PrimaryButton(label: _registering ? 'Registrando...' : _buttonLabel, icon: Icons.fingerprint_rounded, loading: _registering, onTap: _registering ? null : _registerBeat),
      const SizedBox(height: 10),
      // Transparência (LGPD): o local é coletado só no momento da batida, se o aparelho permitir.
      const Row(children: [
        Icon(Icons.location_on_outlined, size: 14, color: kColorTextSecond),
        SizedBox(width: 4),
        Expanded(child: Text('Sua localização é registrada junto com cada batida, se o aparelho permitir.', style: TextStyle(fontFamily: kFontFamily, fontSize: 12, color: kColorTextSecond))),
      ]),
    ]));
  }

  Widget _buildWorkedTodayCard() {
    final today = _todayMirror;
    final expected = today?.expectedMinutes ?? 0;
    final caption = today != null && today.isHoliday
        ? 'Trabalhadas hoje\n${today.holidayLabel}: ${today.holidayName}'
        : expected > 0 ? 'Trabalhadas hoje\nde ${formatMinutes(expected)} previstas' : 'Trabalhadas hoje\nsem jornada prevista';
    return InfoCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const IconBadge(icon: Icons.timelapse_rounded, color: kColorAccent),
      const SizedBox(height: 14),
      Ticker(interval: const Duration(seconds: 30), builder: (_, now) {
        final worked = _todayRecord?.workedMinutesAt(now) ?? 0;
        return Text(worked == 0 ? '--:--' : formatMinutes(worked), style: const TextStyle(fontFamily: kFontFamily, fontSize: 28, fontWeight: FontWeight.w800, color: kColorTextPrimary));
      }),
      const SizedBox(height: 2),
      Text(caption, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: kFontFamily, fontSize: 12, color: kColorTextSecond, height: 1.4)),
    ]));
  }

  Widget _buildBalanceCard() {
    final balance = _monthMirror?.balanceMinutes ?? 0;
    final color = balance < 0 ? kColorWarning : kColorSuccess;
    return InfoCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      IconBadge(icon: Icons.account_balance_wallet_outlined, color: color),
      const SizedBox(height: 14),
      Text(formatBalance(balance), style: TextStyle(fontFamily: kFontFamily, fontSize: 28, fontWeight: FontWeight.w800, color: color)),
      const SizedBox(height: 2),
      const Text('Saldo do mês', style: TextStyle(fontFamily: kFontFamily, fontSize: 12, color: kColorTextSecond, height: 1.4)),
      InkWell(
        onTap: widget.onOpenMirror,
        child: const Padding(padding: EdgeInsets.symmetric(vertical: 4), child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text('Ver espelho', style: TextStyle(fontFamily: kFontFamily, fontSize: 12, fontWeight: FontWeight.w700, color: kColorPrimary)),
          SizedBox(width: 4),
          Icon(Icons.arrow_forward_rounded, size: 14, color: kColorPrimary),
        ])),
      ),
    ]));
  }
}

class _MessageBanner extends StatelessWidget {
  final String message; final bool isError; final VoidCallback onClose;
  const _MessageBanner({required this.message, required this.isError, required this.onClose});
  @override Widget build(BuildContext context) {
    final color = isError ? kColorError : kColorSuccess;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        Icon(isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded, color: color, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(message, style: TextStyle(fontFamily: kFontFamily, fontSize: 13, fontWeight: FontWeight.w600, color: color))),
        IconButton(icon: Icon(Icons.close_rounded, size: 18, color: color), onPressed: onClose),
      ]),
    );
  }
}
