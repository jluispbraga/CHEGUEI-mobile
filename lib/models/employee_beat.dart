class Beat {
  final int id;
  final String type;      // 'en' | 'ex'
  final String typeDisplay;

  const Beat({required this.id, required this.type, required this.typeDisplay});

  factory Beat.fromJson(Map<String, dynamic> json) => Beat(
    id:          (json['id'] as num).toInt(),
    type:        json['type'] as String? ?? '',
    typeDisplay: json['type_display'] ?? json['type'] ?? '',
  );
}

class EmployeeBeat {
  final int id;
  final int employeeId;
  final String date;
  final Beat beat;
  final double? latitude;
  final double? longitude;
  final DateTime createdAt;

  const EmployeeBeat({
    required this.id,
    required this.employeeId,
    required this.date,
    required this.beat,
    required this.createdAt,
    this.latitude,
    this.longitude,
  });

  factory EmployeeBeat.fromJson(Map<String, dynamic> json) {
    final beatData = json['beat'] is Map
        ? Beat.fromJson(json['beat'] as Map<String, dynamic>)
        : Beat(id: (json['beat'] as num?)?.toInt() ?? 0, type: '', typeDisplay: '');

    return EmployeeBeat(
      id:         (json['id'] as num).toInt(),
      employeeId: (json['employee'] is Map
          ? (json['employee']['id'] as num)
          : (json['employee'] as num)).toInt(),
      date:       json['date'] as String,
      beat:       beatData,
      latitude:   (json['latitude']  as num?)?.toDouble(),
      longitude:  (json['longitude'] as num?)?.toDouble(),
      createdAt:  DateTime.parse(json['created_at'] as String),
    );
  }

  String get timeDisplay {
    final h = createdAt.hour.toString().padLeft(2, '0');
    final m = createdAt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  bool get hasLocation => latitude != null && longitude != null;

  /// 'en' = Entrada, 'ex' = SaÃ­da
  bool get isEntry => beat.type == 'en';
}
