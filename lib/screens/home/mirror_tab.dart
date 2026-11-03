import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../app_config.dart';
import '../../models/employee.dart';
import '../../models/time_mirror.dart';
import '../../services/api_service.dart';
import '../../utils/time_format.dart';
import '../../widgets/info_card.dart';
import '../../widgets/mirror_widgets.dart';

/// Filtros de resultado da folha de ponto.
enum _ResultFilter { all, positive, negative, absence }

extension on _ResultFilter {
  String get label => const {
    _ResultFilter.all: 'Todos',
    _ResultFilter.positive: 'Saldo positivo',
    _ResultFilter.negative: 'Saldo negativo',
    _ResultFilter.absence: 'Faltas',
  }[this]!;

  bool matches(MirrorDay day, DateTime now) => switch (this) {
    _ResultFilter.all => true,
    _ResultFilter.positive => day.balanceMinutes > 0,
    _ResultFilter.negative => day.balanceMinutes < 0 && day.absenceMinutes == 0,
    _ResultFilter.absence => day.status(now) == MirrorDayStatus.absence,
  };
}

/// Aba "Espelho": resumo do mês e folha de ponto dia a dia, calculados pela API.
class MirrorTab extends StatefulWidget {
  final Employee employee;
  /// Recarrega quando muda (ex.: após uma marcação na aba de ponto).
  final ValueNotifier<int> dataVersion;
  const MirrorTab({super.key, required this.employee, required this.dataVersion});
  @override State<MirrorTab> createState() => _MirrorTabState();
}

class _MirrorTabState extends State<MirrorTab> with AutomaticKeepAliveClientMixin {
  @override bool get wantKeepAlive => true;

  DateTime _month = DateTime(officialNow().year, officialNow().month);
  TimeMirror? _mirror; bool _loading = true; String? _error;
  _ResultFilter _filter = _ResultFilter.all;

  @override void initState() { super.initState(); widget.dataVersion.addListener(_fetch); _fetch(); }
  @override void dispose() { widget.dataVersion.removeListener(_fetch); super.dispose(); }

  bool get _isCurrentMonth { final now = officialNow(); return _month.year == now.year && _month.month == now.month; }

  Future<void> _fetch() async {
    setState(() { _loading = true; _error = null; });
    final fmt = DateFormat('yyyy-MM-dd');
    final lastDay = DateTime(_month.year, _month.month + 1, 0);
    final end = _isCurrentMonth ? officialNow() : lastDay;
    try {
      final mirror = await ApiService.fetchTimeMirror(employeeId: widget.employee.id, startDate: fmt.format(_month), endDate: fmt.format(end));
      if (mounted) setState(() { _mirror = mirror; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  void _changeMonth(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
    _fetch();
  }

  @override Widget build(BuildContext context) {
    super.build(context);
    final now = officialNow();
    final days = (_mirror?.days ?? const <MirrorDay>[]).reversed.where((d) => _filter.matches(d, now)).toList();
    return RefreshIndicator(
      onRefresh: _fetch,
      child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 32), children: [
        _buildMonthSelector(),
        const SizedBox(height: 12),
        if (_loading)
          const Padding(padding: EdgeInsets.only(top: 48), child: Center(child: CircularProgressIndicator()))
        else if (_error != null)
          _EmptyState(icon: Icons.cloud_off_rounded, message: _error!)
        else ...[
          _buildSummary(_mirror!),
          const SizedBox(height: 16),
          _buildFilters(),
          const SizedBox(height: 12),
          if (days.isEmpty)
            const _EmptyState(icon: Icons.event_available_rounded, message: 'Nenhum dia encontrado para este filtro.')
          else
            InfoCard(padding: EdgeInsets.zero, child: Column(children: [
              for (var i = 0; i < days.length; i++) ...[
                if (i > 0) const Divider(height: 1, color: kColorBorder),
                _DayTile(day: days[i], now: now, onTap: () => _showDayDetails(days[i], now)),
              ],
            ])),
        ],
      ]),
    );
  }

  Widget _buildMonthSelector() {
    return InfoCard(padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2), child: Row(children: [
      IconButton(icon: const Icon(Icons.chevron_left_rounded), tooltip: 'Mês anterior', onPressed: () => _changeMonth(-1)),
      Expanded(child: Column(children: [
        const Text('Período', style: TextStyle(fontFamily: kFontFamily, fontSize: 11, color: kColorTextSecond)),
        Text(toBeginningOfSentenceCase(DateFormat('MMMM y', 'pt_BR').format(_month)), style: const TextStyle(fontFamily: kFontFamily, fontSize: 16, fontWeight: FontWeight.w800, color: kColorTextPrimary)),
      ])),
      IconButton(icon: const Icon(Icons.chevron_right_rounded), tooltip: 'Próximo mês', onPressed: _isCurrentMonth ? null : () => _changeMonth(1)),
    ]));
  }

  Widget _buildSummary(TimeMirror mirror) {
    final balance = mirror.balanceMinutes;
    final color = balance < 0 ? kColorWarning : kColorSuccess;
    return InfoCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const IconBadge(icon: Icons.account_balance_wallet_outlined, size: 36),
        const SizedBox(width: 10),
        const Expanded(child: Text('Banco de horas', style: TextStyle(fontFamily: kFontFamily, fontSize: 16, fontWeight: FontWeight.w800, color: kColorTextPrimary))),
        if (_isCurrentMonth) const _Tag(label: 'Mês aberto'),
      ]),
      const SizedBox(height: 14),
      Text(formatBalance(balance), style: TextStyle(fontFamily: kFontFamily, fontSize: 34, fontWeight: FontWeight.w800, color: color)),
      const Text('Saldo do período', style: TextStyle(fontFamily: kFontFamily, fontSize: 12, color: kColorTextSecond)),
      const SizedBox(height: 14),
      const Divider(height: 1, color: kColorBorder),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(child: _Metric(value: formatMinutes(mirror.workedMinutes), label: 'Trabalhado')),
        Expanded(child: _Metric(value: '+${formatMinutes(mirror.extraMinutes)}', label: 'Horas extras', color: kColorSuccess)),
        Expanded(child: _Metric(value: '${mirror.absenceDays}', label: mirror.absenceDays == 1 ? 'Falta' : 'Faltas', color: mirror.absenceDays > 0 ? kColorError : kColorTextPrimary)),
      ]),
    ]));
  }

  Widget _buildFilters() {
    return SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
      for (final f in _ResultFilter.values) Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(f.label), selected: _filter == f, showCheckmark: false,
          onSelected: (_) => setState(() => _filter = f),
          selectedColor: kColorPrimary.withValues(alpha: 0.12),
          labelStyle: TextStyle(fontFamily: kFontFamily, fontSize: 13, fontWeight: FontWeight.w600, color: _filter == f ? kColorPrimary : kColorTextSecond),
          side: BorderSide(color: _filter == f ? kColorPrimary : kColorBorder),
          backgroundColor: Colors.white,
        ),
      ),
    ]));
  }

  void _showDayDetails(MirrorDay day, DateTime now) {
    showModalBottomSheet(
      context: context, showDragHandle: true, backgroundColor: Colors.white,
      builder: (_) => SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 20), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(toBeginningOfSentenceCase(DateFormat("EEEE, d 'de' MMMM", 'pt_BR').format(day.date)), style: const TextStyle(fontFamily: kFontFamily, fontSize: 18, fontWeight: FontWeight.w800, color: kColorTextPrimary))),
          DayResultChip(day: day, now: now),
        ]),
        const SizedBox(height: 16),
        if (day.isHoliday) Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [
          Icon(day.isBridgeDay ? Icons.beach_access_rounded : Icons.celebration_rounded, size: 18, color: kColorPrimary),
          const SizedBox(width: 8),
          Expanded(child: Text('${day.holidayLabel}: ${day.holidayName}', style: const TextStyle(fontFamily: kFontFamily, fontSize: 14, fontWeight: FontWeight.w700, color: kColorPrimary))),
        ])),
        _DetailRow(label: 'Previsto', value: day.expectedMinutes > 0 ? formatMinutes(day.expectedMinutes) : (day.isHoliday ? 'Sem expediente' : 'Folga')),
        _DetailRow(label: 'Entrada', value: shortTime(day.checkIn) ?? '--:--', location: day.locations['check_in']),
        _DetailRow(label: 'Saída para almoço', value: shortTime(day.lunchStart) ?? '--:--', location: day.locations['lunch_start']),
        _DetailRow(label: 'Retorno do almoço', value: shortTime(day.lunchEnd) ?? '--:--', location: day.locations['lunch_end']),
        _DetailRow(label: 'Saída', value: shortTime(day.checkOut) ?? '--:--', location: day.locations['check_out']),
        if (day.locations.isNotEmpty) const Padding(padding: EdgeInsets.only(top: 4), child: Text('Toque no alfinete para ver onde o ponto foi batido.', style: TextStyle(fontFamily: kFontFamily, fontSize: 12, color: kColorTextSecond))),
        const Divider(height: 24, color: kColorBorder),
        _DetailRow(label: 'Trabalhado', value: formatMinutes(day.workedMinutes), bold: true),
        if (day.extraMinutes > 0) _DetailRow(label: 'Horas extras', value: '+${formatMinutes(day.extraMinutes)}', color: kColorSuccess),
        if (day.delayMinutes > 0) _DetailRow(label: 'Atraso / saída antecipada', value: '-${formatMinutes(day.delayMinutes)}', color: kColorWarning),
        if (day.absenceMinutes > 0) _DetailRow(label: 'Falta', value: '-${formatMinutes(day.absenceMinutes)}', color: kColorError),
      ]))),
    );
  }
}

/// Uma linha da folha de ponto: data, previsto, marcações, horas trabalhadas e resultado.
class _DayTile extends StatelessWidget {
  final MirrorDay day; final DateTime now; final VoidCallback onTap;
  const _DayTile({required this.day, required this.now, required this.onTap});
  @override Widget build(BuildContext context) {
    final isToday = day.isToday(now);
    final expected = day.isHoliday
        ? '${day.holidayLabel} · ${day.holidayName}'
        : day.isWeekend && !day.hasMarks
            ? 'Folga semanal'
            : day.expectedMinutes > 0 ? 'Previsto ${formatMinutes(day.expectedMinutes)}' : 'Sem jornada prevista';
    return InkWell(onTap: onTap, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), child: Row(children: [
      Container(
        width: 52, padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(color: isToday ? kColorPrimary : kColorSurface, borderRadius: BorderRadius.circular(12)),
        child: Column(children: [
          Text(DateFormat('EEE', 'pt_BR').format(day.date).replaceAll('.', '').toUpperCase(), style: TextStyle(fontFamily: kFontFamily, fontSize: 10, fontWeight: FontWeight.w600, color: isToday ? Colors.white70 : kColorTextSecond)),
          Text(DateFormat('dd/MM').format(day.date), style: TextStyle(fontFamily: kFontFamily, fontSize: 14, fontWeight: FontWeight.w800, color: isToday ? Colors.white : kColorTextPrimary)),
        ]),
      ),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          if (day.isHoliday) ...[Icon(day.isBridgeDay ? Icons.beach_access_rounded : Icons.celebration_rounded, size: 14, color: kColorPrimary), const SizedBox(width: 4)],
          Flexible(child: Text(expected, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: kFontFamily, fontSize: 12, color: day.isHoliday ? kColorPrimary : kColorTextSecond, fontWeight: day.isHoliday ? FontWeight.w600 : FontWeight.w400))),
        ]),
        if (day.hasMarks) ...[const SizedBox(height: 6), DayMarksRow(day: day, now: now)],
      ])),
      const SizedBox(width: 8),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(day.hasMarks ? formatMinutes(day.workedMinutes) : '00:00', style: const TextStyle(fontFamily: kFontFamily, fontSize: 15, fontWeight: FontWeight.w800, color: kColorTextPrimary)),
        const SizedBox(height: 6),
        DayResultChip(day: day, now: now),
      ]),
    ])));
  }
}

class _Metric extends StatelessWidget {
  final String value; final String label; final Color color;
  const _Metric({required this.value, required this.label, this.color = kColorTextPrimary});
  @override Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(value, style: TextStyle(fontFamily: kFontFamily, fontSize: 17, fontWeight: FontWeight.w800, color: color)),
    Text(label, style: const TextStyle(fontFamily: kFontFamily, fontSize: 12, color: kColorTextSecond)),
  ]);
}

class _DetailRow extends StatelessWidget {
  final String label; final String value; final Color color; final bool bold;
  /// Local da marcação: mostra um alfinete que abre o ponto no mapa.
  final PunchLocation? location;
  const _DetailRow({required this.label, required this.value, this.color = kColorTextPrimary, this.bold = false, this.location});
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(children: [
    Expanded(child: Text(label, style: const TextStyle(fontFamily: kFontFamily, fontSize: 14, color: kColorTextSecond))),
    if (location case final loc?) InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => launchUrl(loc.mapsUri, mode: LaunchMode.externalApplication),
      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.location_on_rounded, size: 18, color: kColorPrimary),
        if (loc.accuracy != null) Text('±${loc.accuracy!.round()} m', style: const TextStyle(fontFamily: kFontFamily, fontSize: 11, color: kColorTextSecond)),
      ])),
    ),
    Text(value, style: TextStyle(fontFamily: kFontFamily, fontSize: 15, fontWeight: bold ? FontWeight.w800 : FontWeight.w700, color: color)),
  ]));
}

class _Tag extends StatelessWidget {
  final String label;
  const _Tag({required this.label});
  @override Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: kColorPrimary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
    child: Text(label, style: const TextStyle(fontFamily: kFontFamily, fontSize: 12, fontWeight: FontWeight.w600, color: kColorPrimary)),
  );
}

class _EmptyState extends StatelessWidget {
  final IconData icon; final String message;
  const _EmptyState({required this.icon, required this.message});
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 40), child: Column(children: [
    Icon(icon, size: 48, color: kColorTextSecond.withValues(alpha: 0.5)),
    const SizedBox(height: 10),
    Text(message, textAlign: TextAlign.center, style: const TextStyle(fontFamily: kFontFamily, fontSize: 14, color: kColorTextSecond)),
  ]));
}
