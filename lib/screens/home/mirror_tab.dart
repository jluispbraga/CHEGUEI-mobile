import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../app_config.dart';
import '../../models/employee.dart';
import '../../models/journey_record.dart';
import '../../services/api_service.dart';

class MirrorTab extends StatefulWidget {
  final Employee employee;
  const MirrorTab({super.key, required this.employee});

  @override
  State<MirrorTab> createState() => _MirrorTabState();
}

class _MirrorTabState extends State<MirrorTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  DateTime _selectedMonth = DateTime.now();
  List<JourneyRecord> _records = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _fetchRecords();
  }

  Future<void> _fetchRecords() async {
    setState(() => _loading = true);
    final year  = _selectedMonth.year;
    final month = _selectedMonth.month;
    final start = DateFormat('yyyy-MM-dd').format(DateTime(year, month, 1));
    final end   = DateFormat('yyyy-MM-dd').format(DateTime(year, month + 1, 0));

    try {
      final result = await ApiService.fetchJourneyRecords(
        employeeId: widget.employee.id,
        startDate: start,
        endDate: end,
      );
      if (mounted) {
        setState(() {
          _records = result.results.reversed.toList(); // mais recente primeiro
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _prevMonth() {
    setState(() => _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1));
    _fetchRecords();
  }

  void _nextMonth() {
    if (_selectedMonth.year == DateTime.now().year && _selectedMonth.month == DateTime.now().month) return;
    setState(() => _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1));
    _fetchRecords();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Column(
      children: [
        // â”€â”€ Month selector â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: kColorPrimary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(width: 6, height: 6,
                      decoration: const BoxDecoration(color: kColorSuccess, shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    const Text('Espelho aberto',
                      style: TextStyle(fontFamily: kFontFamily, fontSize: 13,
                        fontWeight: FontWeight.w700, color: kColorPrimary)),
                  ],
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.chevron_left_rounded),
                onPressed: _prevMonth,
                visualDensity: VisualDensity.compact,
              ),
              Text(
                DateFormat('MMM yyyy', 'pt_BR').format(_selectedMonth),
                style: const TextStyle(fontFamily: kFontFamily, fontWeight: FontWeight.w700, fontSize: 14),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: _nextMonth,
                color: (_selectedMonth.month == DateTime.now().month &&
                    _selectedMonth.year == DateTime.now().year)
                    ? Colors.grey.shade300
                    : null,
              ),
            ],
          ),
        ),
        // â”€â”€ Records list â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _records.isEmpty
                  ? Center(
                      child: Text('Nenhum registro neste mÃªs.',
                        style: TextStyle(fontFamily: kFontFamily, fontSize: 14, color: Colors.grey.shade400)),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: _records.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, i) => _DayCard(record: _records[i]),
                    ),
        ),
      ],
    );
  }
}

class _DayCard extends StatelessWidget {
  final JourneyRecord record;
  const _DayCard({required this.record});

  @override
  Widget build(BuildContext context) {
    final date    = DateTime.parse(record.date);
    final wd      = DateFormat('EEE', 'pt_BR').format(date).toUpperCase().substring(0, 3);
    final day     = date.day.toString();
    final balance = record.balanceDisplay;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          // Date column
          Container(
            width: 52,
            padding: const EdgeInsets.only(right: 12),
            child: Column(
              children: [
                Text(wd, style: const TextStyle(fontFamily: kFontFamily, fontSize: 11,
                    color: kColorTextSecond, fontWeight: FontWeight.w600)),
                Text(day, style: const TextStyle(fontFamily: kFontFamily, fontSize: 22,
                    fontWeight: FontWeight.w800, color: kColorTextPrimary)),
              ],
            ),
          ),
          Container(width: 1, height: 40, color: const Color(0xFFE2E8F0)),
          const SizedBox(width: 14),
          // Worked
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Trabalhado',
                  style: TextStyle(fontFamily: kFontFamily, fontSize: 11, color: kColorTextSecond)),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.schedule_outlined, size: 12, color: kColorTextSecond),
                      const SizedBox(width: 4),
                      Text(record.workedDisplay,
                        style: const TextStyle(fontFamily: kFontFamily, fontSize: 13,
                            fontWeight: FontWeight.w700, color: kColorTextPrimary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Balance badge
          if (balance != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: (record.isPositiveBalance
                        ? kColorSuccess
                        : const Color(0xFFF97316))
                    .withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                balance,
                style: TextStyle(
                  fontFamily: kFontFamily,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: record.isPositiveBalance ? kColorSuccess : const Color(0xFFF97316),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
