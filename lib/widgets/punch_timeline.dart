import 'package:flutter/material.dart';
import '../app_config.dart';
import '../models/journey_record.dart';
import '../utils/time_format.dart';
import 'info_card.dart';

/// Nome, ícone e cor de cada tipo de marcação.
extension PunchTypeStyle on PunchType {
  String get label => const {
    PunchType.checkIn: 'Entrada',
    PunchType.lunchStart: 'Saída para almoço',
    PunchType.lunchEnd: 'Retorno do almoço',
    PunchType.checkOut: 'Saída',
  }[this]!;

  IconData get icon => const {
    PunchType.checkIn: Icons.login_rounded,
    PunchType.lunchStart: Icons.restaurant_rounded,
    PunchType.lunchEnd: Icons.work_history_rounded,
    PunchType.checkOut: Icons.logout_rounded,
  }[this]!;

  Color get color => switch (this) {
    PunchType.checkIn || PunchType.lunchEnd => kColorSuccess,
    PunchType.lunchStart => kColorWarning,
    PunchType.checkOut => kColorPrimary,
  };
}

/// Linha do tempo vertical das marcações de hoje, terminando com um lembrete da próxima.
class PunchTimeline extends StatelessWidget {
  final JourneyRecord? record;
  const PunchTimeline({super.key, required this.record});

  @override Widget build(BuildContext context) {
    final punches = record?.punches ?? const <PunchType, String>{};
    final next = record?.nextPunch ?? PunchType.checkIn;
    final dayClosed = record?.isComplete ?? false;
    final rows = <_TimelineRow>[
      for (final entry in punches.entries)
        _TimelineRow(
          dotColor: entry.key.color,
          child: Row(children: [
            IconBadge(icon: entry.key.icon, color: entry.key.color, size: 40),
            const SizedBox(width: 14),
            Expanded(child: Text(_labelFor(entry.key), style: const TextStyle(fontFamily: kFontFamily, fontSize: 14, color: kColorTextSecond))),
            Text(shortTime(entry.value)!, style: const TextStyle(fontFamily: kFontFamily, fontSize: 18, fontWeight: FontWeight.w800, color: kColorTextPrimary)),
          ]),
        ),
      if (!dayClosed)
        _TimelineRow(
          dotColor: kColorPrimary, hollow: true,
          child: Row(children: [
            IconBadge(icon: next.icon, color: kColorTextSecond, size: 40),
            const SizedBox(width: 14),
            Expanded(child: Text(_reminder(next, punches.isEmpty), style: const TextStyle(fontFamily: kFontFamily, fontSize: 14, color: kColorTextSecond))),
          ]),
        ),
    ];
    return Column(children: [
      for (var i = 0; i < rows.length; i++) _TimelineConnector(isFirst: i == 0, isLast: i == rows.length - 1, child: rows[i]),
    ]);
  }

  /// Sem almoço, a 2ª batida é uma saída provisória: pode virar "saída para almoço".
  String _labelFor(PunchType type) =>
      type == PunchType.checkOut && record?.lunchStart == null ? 'Saída (ou saída para almoço)' : type.label;

  String _reminder(PunchType next, bool noPunches) {
    if (noPunches) return 'Nenhuma marcação hoje. Comece pela entrada.';
    return switch (next) {
      PunchType.lunchEnd => 'Voltou do almoço? Marque o retorno.',
      PunchType.checkOut => 'Lembre-se de marcar o ponto de saída.',
      _ => 'Próxima marcação: ${next.label.toLowerCase()}.',
    };
  }
}

class _TimelineRow extends StatelessWidget {
  final Widget child; final Color dotColor; final bool hollow;
  const _TimelineRow({required this.child, required this.dotColor, this.hollow = false});
  @override Widget build(BuildContext context) => InfoCard(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), child: child);
}

/// Desenha o trilho e a bolinha à esquerda de cada item da linha do tempo.
class _TimelineConnector extends StatelessWidget {
  final _TimelineRow child; final bool isFirst; final bool isLast;
  const _TimelineConnector({required this.child, required this.isFirst, required this.isLast});
  @override Widget build(BuildContext context) {
    return IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SizedBox(width: 24, child: Column(children: [
        Expanded(child: Container(width: 2, color: isFirst ? Colors.transparent : kColorBorder)),
        Container(
          width: 12, height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: child.hollow ? Colors.white : child.dotColor,
            border: Border.all(color: child.dotColor, width: 2),
          ),
        ),
        Expanded(child: Container(width: 2, color: isLast ? Colors.transparent : kColorBorder)),
      ])),
      const SizedBox(width: 10),
      Expanded(child: Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: child)),
    ]));
  }
}
