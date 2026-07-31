import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../app_config.dart';
import '../../models/employee.dart';
import '../../models/journey_record.dart';
import '../../services/api_service.dart';

class MirrorTab extends StatefulWidget {
  final Employee employee; const MirrorTab({super.key, required this.employee});
  @override State<MirrorTab> createState() => _MirrorTabState();
}

class _MirrorTabState extends State<MirrorTab> with AutomaticKeepAliveClientMixin {
  @override bool get wantKeepAlive => true;
  DateTime _selectedMonth = DateTime.now(); List<JourneyRecord> _records = []; bool _loading = false;
  @override void initState() { super.initState(); _fetchRecords(); }

  Future<void> _fetchRecords() async {
    setState(() => _loading = true);
    final year = _selectedMonth.year; final month = _selectedMonth.month;
    final start = DateFormat('yyyy-MM-dd').format(DateTime(year, month, 1)); final end = DateFormat('yyyy-MM-dd').format(DateTime(year, month + 1, 0));
    try {
      final result = await ApiService.fetchJourneyRecords(employeeId: widget.employee.id, startDate: start, endDate: end);
      if (mounted) setState(() { _records = result.results.reversed.toList(); _loading = false; });
    } catch (_) { if (mounted) setState(() => _loading = false); }
  }
  @override Widget build(BuildContext context) {
    super.build(context);
    return Column(children: [
      Padding(padding: const EdgeInsets.all(16), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        IconButton(icon: const Icon(Icons.chevron_left), onPressed: () { setState(() => _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1)); _fetchRecords(); }),
        Text(DateFormat('MMM yyyy', 'pt_BR').format(_selectedMonth), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        IconButton(icon: const Icon(Icons.chevron_right), onPressed: () { setState(() => _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1)); _fetchRecords(); }),
      ])),
      Expanded(child: _loading ? const Center(child: CircularProgressIndicator()) : ListView.builder(
        itemCount: _records.length, itemBuilder: (_, i) {
          final r = _records[i]; final date = DateTime.tryParse(r.date) ?? DateTime.now();
          return Card(margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), child: ListTile(
            title: Text('${date.day}/${date.month} - Trabalhado: ${r.workedDisplay}'),
            subtitle: Text('Saldo: ${r.balanceDisplay ?? '--:--'}'),
          ));
        }
      ))
    ]);
  }
}
