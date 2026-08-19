class Beat {
  final int id; final String type; final String typeDisplay;
  const Beat({required this.id, required this.type, required this.typeDisplay});
  factory Beat.fromJson(Map<String, dynamic> json) {
    String typeStr = json['type'] as String? ?? '';
    String display = json['type_display'] as String? ?? const {'en': 'Entrada', 'ex': 'Saída', 'ls': 'Saída Almoço', 'le': 'Retorno Almoço'}[typeStr] ?? typeStr;
    return Beat(id: (json['id'] as num).toInt(), type: typeStr, typeDisplay: display);
  }
}
class EmployeeBeat {
  final int id; final int employeeId; final String date; final Beat beat;
  final double? latitude; final double? longitude; final DateTime createdAt;
  const EmployeeBeat({required this.id, required this.employeeId, required this.date, required this.beat, required this.createdAt, this.latitude, this.longitude});
  factory EmployeeBeat.fromJson(Map<String, dynamic> json) {
    final beatData = json['beat'] is Map ? Beat.fromJson(json['beat'] as Map<String, dynamic>) : Beat(id: (json['beat'] as num?)?.toInt() ?? 0, type: '', typeDisplay: '');
    return EmployeeBeat(
      id:         (json['id'] as num).toInt(),
      employeeId: (json['employee'] is Map
          ? (json['employee']['id'] as num)
          : (json['employee'] as num)).toInt(),
      date:       json['date'] as String,
      beat:       beatData,
      latitude:   (json['latitude']  as num?)?.toDouble(),
      longitude:  (json['longitude'] as num?)?.toDouble(),
      createdAt:  DateTime.tryParse(json['created_at']?.toString() ?? '')?.toLocal() ?? DateTime.now(),
    );
  }
  String get timeDisplay {
    final h = createdAt.hour.toString().padLeft(2, '0');
    final m = createdAt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
  bool get hasLocation => latitude != null && longitude != null;
  bool get isEntry => beat.type == 'en';
}
