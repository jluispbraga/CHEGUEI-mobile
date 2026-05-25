class JourneyRecord {
  final int id;
  final String date;
  final String? checkIn;
  final String? lunchStart;
  final String? lunchEnd;
  final String? checkOut;
  final int? workedMinutes;
  final int? lunchBreakMinutes;

  const JourneyRecord({
    required this.id,
    required this.date,
    this.checkIn,
    this.lunchStart,
    this.lunchEnd,
    this.checkOut,
    this.workedMinutes,
    this.lunchBreakMinutes,
  });

  factory JourneyRecord.fromJson(Map<String, dynamic> json) => JourneyRecord(
    id:                 (json['id'] as num).toInt(),
    date:               json['date'] as String,
    checkIn:            json['check_in']  as String?,
    lunchStart:         json['lunch_start'] as String?,
    lunchEnd:           json['lunch_end']   as String?,
    checkOut:           json['check_out']   as String?,
    workedMinutes:      (json['worked_minutes'] as num?)?.toInt(),
    lunchBreakMinutes:  (json['lunch_break_minutes'] as num?)?.toInt(),
  );

  String get workedDisplay {
    final m = workedMinutes;
    if (m == null) return '--:--';
    final h = (m ~/ 60).toString().padLeft(2, '0');
    final min = (m % 60).toString().padLeft(2, '0');
    return '$h:$min';
  }

  /// Diferença em relação a 8h (480 min) de jornada padrão.
  String? get balanceDisplay {
    final m = workedMinutes;
    if (m == null || checkOut == null) return null;
    final diff = m - 480;
    final abs  = diff.abs();
    final h    = (abs ~/ 60).toString().padLeft(2, '0');
    final min  = (abs % 60).toString().padLeft(2, '0');
    return '${diff >= 0 ? '+' : '-'}$h:$min';
  }

  bool get isPositiveBalance {
    final m = workedMinutes;
    return m != null && m >= 480;
  }
}
