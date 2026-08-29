class PaginatedResult<T> {
  final int count; final String? next; final String? previous; final List<T> results;
  const PaginatedResult({required this.count, this.next, this.previous, required this.results});
  factory PaginatedResult.fromJson(dynamic json, T Function(Map<String, dynamic>) fromJson) {
    if (json is List) {
      return PaginatedResult(
        count: json.length,
        results: json.map((e) => fromJson(e as Map<String, dynamic>)).toList(),
      );
    }
    if (json is Map<String, dynamic>) {
      final list = (json['results'] as List? ?? []);
      return PaginatedResult(
        count: (json['count'] as num?)?.toInt() ?? list.length,
        next: json['next'] as String?,
        previous: json['previous'] as String?,
        results: list.map((e) => fromJson(e as Map<String, dynamic>)).toList(),
      );
    }
    return const PaginatedResult(count: 0, results: []);
  }
}
