import 'package:flutter/material.dart';
import '../app_config.dart';
import '../models/time_mirror.dart';
import '../utils/time_format.dart';

/// Rótulo e cor da situação de um dia do espelho.
extension MirrorDayStatusStyle on MirrorDayStatus {
  Color get color => switch (this) {
    MirrorDayStatus.positive => kColorSuccess,
    MirrorDayStatus.negative || MirrorDayStatus.incomplete => kColorWarning,
    MirrorDayStatus.absence => kColorError,
    MirrorDayStatus.onTime || MirrorDayStatus.inProgress || MirrorDayStatus.holiday => kColorPrimary,
    MirrorDayStatus.dayOff => kColorTextSecond,
  };
}

/// Chip com o resultado do dia: saldo (+/-), falta, folga ou em andamento.
class DayResultChip extends StatelessWidget {
  final MirrorDay day; final DateTime now;
  const DayResultChip({super.key, required this.day, required this.now});
  @override Widget build(BuildContext context) {
    final status = day.status(now);
    final label = switch (status) {
      MirrorDayStatus.positive || MirrorDayStatus.negative || MirrorDayStatus.onTime => formatBalance(day.balanceMinutes),
      MirrorDayStatus.absence => 'Falta',
      MirrorDayStatus.inProgress => 'Em andamento',
      MirrorDayStatus.incomplete => 'Sem saída',
      MirrorDayStatus.dayOff => 'Folga',
      MirrorDayStatus.holiday => day.isBridgeDay ? 'Ponte' : 'Feriado',
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: status.color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(fontFamily: kFontFamily, fontSize: 12, fontWeight: FontWeight.w700, color: status.color)),
    );
  }
}

/// Marcações do dia em linha: bolinhas ligadas por um traço, com o horário embaixo.
/// Quando falta a saída, termina com um alerta.
class DayMarksRow extends StatelessWidget {
  final MirrorDay day; final DateTime now;
  const DayMarksRow({super.key, required this.day, required this.now});
  @override Widget build(BuildContext context) {
    final marks = day.marks.map(shortTime).whereType<String>().toList();
    final status = day.status(now);
    final missingExit = status == MirrorDayStatus.incomplete || status == MirrorDayStatus.inProgress;
    final children = <Widget>[];
    for (var i = 0; i < marks.length; i++) {
      if (i > 0) children.add(const _Link(color: kColorSuccess));
      children.add(_Mark(time: marks[i], icon: Icons.schedule_rounded, color: kColorSuccess));
    }
    if (missingExit && marks.isNotEmpty) {
      children..add(const _Link(color: kColorWarning))..add(const _Mark(time: '--:--', icon: Icons.warning_amber_rounded, color: kColorWarning));
    }
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: children);
  }
}

class _Mark extends StatelessWidget {
  final String time; final IconData icon; final Color color;
  const _Mark({required this.time, required this.icon, required this.color});
  @override Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 26, height: 26, decoration: BoxDecoration(color: color.withValues(alpha: 0.15), shape: BoxShape.circle), child: Icon(icon, size: 15, color: color)),
      const SizedBox(height: 3),
      Text(time, style: const TextStyle(fontFamily: kFontFamily, fontSize: 11, fontWeight: FontWeight.w700, color: kColorTextPrimary)),
    ]);
  }
}

class _Link extends StatelessWidget {
  final Color color;
  const _Link({required this.color});
  @override Widget build(BuildContext context) =>
      Flexible(child: Container(height: 2, margin: const EdgeInsets.only(top: 12), constraints: const BoxConstraints(maxWidth: 28), color: color.withValues(alpha: 0.35)));
}
