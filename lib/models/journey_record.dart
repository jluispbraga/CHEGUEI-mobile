import '../utils/time_format.dart';

/// Tipo de marcação, na ordem em que a API (`JourneyRecord.register_beat`) as registra no dia.
enum PunchType { checkIn, lunchStart, lunchEnd, checkOut }

class JourneyRecord {
  final int id; final String date; final String? checkIn; final String? lunchStart; final String? lunchEnd; final String? checkOut; final int? workedMinutes; final int? lunchBreakMinutes;
  const JourneyRecord({required this.id, required this.date, this.checkIn, this.lunchStart, this.lunchEnd, this.checkOut, this.workedMinutes, this.lunchBreakMinutes});
  factory JourneyRecord.fromJson(Map<String, dynamic> json) => JourneyRecord(
    id: (json['id'] as num).toInt(), date: json['date'] as String,
    checkIn: json['check_in'] as String?, lunchStart: json['lunch_start'] as String?, lunchEnd: json['lunch_end'] as String?, checkOut: json['check_out'] as String?,
    workedMinutes: (json['worked_minutes'] as num?)?.toInt(), lunchBreakMinutes: (json['lunch_break_minutes'] as num?)?.toInt(),
  );
  String get workedDisplay {
    final m = workedMinutes; if (m == null) return '--:--';
    return '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
  }
  String? get balanceDisplay {
    final m = workedMinutes; if (m == null || checkOut == null) return null;
    final diff = m - 480; final abs = diff.abs();
    return '${diff >= 0 ? '+' : '-'}${(abs ~/ 60).toString().padLeft(2, '0')}:${(abs % 60).toString().padLeft(2, '0')}';
  }
  bool get isPositiveBalance => workedMinutes != null && workedMinutes! >= 480;

  /// Marcações já feitas no dia, em ordem.
  Map<PunchType, String> get punches => {
    if (checkIn != null) PunchType.checkIn: checkIn!,
    if (lunchStart != null) PunchType.lunchStart: lunchStart!,
    if (lunchEnd != null) PunchType.lunchEnd: lunchEnd!,
    if (checkOut != null) PunchType.checkOut: checkOut!,
  };

  bool get isComplete => checkOut != null && lunchEnd != null;

  /// Próxima marcação esperada pela API. Sem almoço, a 2ª batida fica como saída provisória
  /// e vira saída para almoço quando o funcionário volta (3ª batida).
  PunchType get nextPunch {
    if (checkIn == null || isComplete) return PunchType.checkIn;
    if (lunchStart == null && checkOut == null) return PunchType.checkOut;
    if (lunchStart == null) return PunchType.lunchEnd;
    return PunchType.checkOut;
  }

  /// Minutos trabalhados até [now], contando o período em aberto.
  int workedMinutesAt(DateTime now) {
    final start = minutesOfDay(checkIn);
    if (start == null) return 0;
    final current = now.hour * 60 + now.minute;
    final lunchOut = minutesOfDay(lunchStart);
    final lunchBack = minutesOfDay(lunchEnd);
    final out = minutesOfDay(checkOut);
    if (lunchOut == null) return ((out ?? current) - start).clamp(0, 24 * 60);
    final afternoon = lunchBack == null ? 0 : (out ?? current) - lunchBack;
    return (lunchOut - start + afternoon).clamp(0, 24 * 60);
  }
}
