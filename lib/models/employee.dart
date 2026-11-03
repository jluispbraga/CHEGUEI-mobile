class Employee {
  final int id;
  final String username;
  final String name;
  final String? enterprise;
  final bool isActive;
  const Employee({required this.id, required this.username, required this.name, this.enterprise, this.isActive = true});
  factory Employee.fromJson(Map<String, dynamic> json) {
    final user = json['user'] is Map ? json['user'] as Map<String, dynamic> : null;
    final ent  = json['enterprise'] is Map ? json['enterprise'] as Map<String, dynamic> : null;
    return Employee(
      id: (json['id'] as num).toInt(),
      // Formato da API (user/enterprise aninhados) ou o formato plano salvo por toJson() na sessão
      username: user?['username'] as String? ?? json['username'] as String? ?? '',
      name: user?['name'] as String? ?? json['name'] as String? ?? '',
      enterprise: ent?['name'] as String? ?? (json['enterprise'] is String ? json['enterprise'] as String : null),
      isActive: json['is_active'] as bool? ?? true,
    );
  }
  Map<String, dynamic> toJson() => {'id': id, 'username': username, 'name': name, 'enterprise': enterprise, 'is_active': isActive};
}
