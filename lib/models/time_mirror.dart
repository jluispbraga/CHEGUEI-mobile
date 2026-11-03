/// Situação de um dia no espelho de ponto.
enum MirrorDayStatus { dayOff, holiday, absence, inProgress, incomplete, positive, negative, onTime }

/// Onde uma marcação foi feita (GPS do aparelho no momento da batida).
class PunchLocation {
  final double latitude;
  final double longitude;
  /// Raio de incerteza em metros, quando o aparelho informa.
  final double? accuracy;

  const PunchLocation({required this.latitude, required this.longitude, this.accuracy});

  static PunchLocation? fromJson(dynamic json) {
    if (json is! Map || json['latitude'] is! num || json['longitude'] is! num) return null;
    return PunchLocation(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      accuracy: (json['accuracy'] as num?)?.toDouble(),
    );
  }

  /// Link que abre o ponto no app de mapas do aparelho (ou no navegador).
  Uri get mapsUri => Uri.https('maps.google.com', '/', {'q': '$latitude,$longitude'});
}

/// Um dia do espelho de ponto, como devolvido por `GET /beat/payroll/mirror/`.
class MirrorDay {
  final DateTime date;
  final bool isWeekend;
  final int expectedMinutes;
  final int workedMinutes;
  final String? checkIn;
  final String? lunchStart;
  final String? lunchEnd;
  final String? checkOut;
  final int extraMinutes;
  final int absenceMinutes;
  final int delayMinutes;
  /// Feriado (nacional/local) ou dia ponte: nome e tipo ("national", "holiday", "bridge").
  final String? holidayName;
  final String? holidayKind;
  /// Local de cada marcação, pela chave da API: check_in, lunch_start, lunch_end, check_out.
  final Map<String, PunchLocation> locations;

  const MirrorDay({
    required this.date,
    required this.isWeekend,
    required this.expectedMinutes,
    required this.workedMinutes,
    this.checkIn,
    this.lunchStart,
    this.lunchEnd,
    this.checkOut,
    this.extraMinutes = 0,
    this.absenceMinutes = 0,
    this.delayMinutes = 0,
    this.holidayName,
    this.holidayKind,
    this.locations = const {},
  });

  static Map<String, PunchLocation> _locationsFromJson(dynamic json) {
    if (json is! Map) return const {};
    return {
      for (final entry in json.entries)
        if (PunchLocation.fromJson(entry.value) case final location?) entry.key as String: location,
    };
  }

  /// A API envia horas decimais; arredonda para minutos inteiros.
  static int _hoursToMinutes(dynamic hours) => (((hours as num?) ?? 0) * 60).round();

  factory MirrorDay.fromJson(Map<String, dynamic> json) => MirrorDay(
        date: DateTime.parse(json['date'] as String),
        isWeekend: json['is_weekend'] as bool? ?? false,
        expectedMinutes: _hoursToMinutes(json['expected_hours']),
        workedMinutes: _hoursToMinutes(json['worked_hours']),
        checkIn: json['check_in'] as String?,
        lunchStart: json['lunch_start'] as String?,
        lunchEnd: json['lunch_end'] as String?,
        checkOut: json['check_out'] as String?,
        extraMinutes: _hoursToMinutes(json['extra_50']) + _hoursToMinutes(json['extra_100']),
        absenceMinutes: _hoursToMinutes(json['absence']),
        delayMinutes: _hoursToMinutes(json['delay']),
        holidayName: json['holiday_name'] as String?,
        holidayKind: json['holiday_kind'] as String?,
        locations: _locationsFromJson(json['locations']),
      );

  /// Marcações do dia na ordem em que acontecem (só as existentes).
  List<String> get marks => [checkIn, lunchStart, lunchEnd, checkOut].whereType<String>().toList();

  bool get hasMarks => marks.isNotEmpty;

  bool get isHoliday => holidayName != null;

  bool get isBridgeDay => holidayKind == 'bridge';

  /// "Feriado" ou "Dia ponte", para exibir junto com o nome.
  String? get holidayLabel => !isHoliday ? null : (isBridgeDay ? 'Dia ponte' : 'Feriado');

  /// Saldo do dia em minutos: horas extras menos faltas e atrasos.
  int get balanceMinutes => extraMinutes - absenceMinutes - delayMinutes;

  bool isToday(DateTime now) => date.year == now.year && date.month == now.month && date.day == now.day;

  MirrorDayStatus status(DateTime now) {
    if (absenceMinutes > 0) return MirrorDayStatus.absence;
    if (!hasMarks && isHoliday) return MirrorDayStatus.holiday;
    if (!hasMarks) return isToday(now) && !isWeekend ? MirrorDayStatus.inProgress : MirrorDayStatus.dayOff;
    if (checkOut == null) return isToday(now) ? MirrorDayStatus.inProgress : MirrorDayStatus.incomplete;
    if (balanceMinutes > 0) return MirrorDayStatus.positive;
    if (balanceMinutes < 0) return MirrorDayStatus.negative;
    return MirrorDayStatus.onTime;
  }
}

/// Espelho de ponto de um período.
class TimeMirror {
  final DateTime startDate;
  final DateTime endDate;
  final List<MirrorDay> days;

  const TimeMirror({required this.startDate, required this.endDate, required this.days});

  factory TimeMirror.fromJson(Map<String, dynamic> json) => TimeMirror(
        startDate: DateTime.parse(json['start_date'] as String),
        endDate: DateTime.parse(json['end_date'] as String),
        days: (json['daily_details'] as List? ?? [])
            .whereType<Map>()
            .map((d) => MirrorDay.fromJson(d.cast<String, dynamic>()))
            .toList(),
      );

  int get workedMinutes => days.fold(0, (sum, d) => sum + d.workedMinutes);

  int get balanceMinutes => days.fold(0, (sum, d) => sum + d.balanceMinutes);

  int get extraMinutes => days.fold(0, (sum, d) => sum + d.extraMinutes);

  int get absenceDays => days.where((d) => d.absenceMinutes > 0).length;
}
