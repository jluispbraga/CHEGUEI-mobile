class PaginatedResult<T> {
  final int count;
  final String? next;
  final String? previous;
  final List<T> results;

  const PaginatedResult({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory PaginatedResult.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) =>
      PaginatedResult(
        count:    (json['count'] as num?)?.toInt() ?? 0,
        next:     json['next']     as String?,
        previous: json['previous'] as String?,
        results:  (json['results'] as List)
            .map((e) => fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
