class Keyword {
  final String id;
  final String name;
  final String pattern;
  final bool enabled;
  final DateTime createdAt;

  const Keyword({
    required this.id,
    required this.name,
    required this.pattern,
    required this.enabled,
    required this.createdAt,
  });

  Keyword copyWith({
    String? id,
    String? name,
    String? pattern,
    bool? enabled,
    DateTime? createdAt,
  }) {
    return Keyword(
      id: id ?? this.id,
      name: name ?? this.name,
      pattern: pattern ?? this.pattern,
      enabled: enabled ?? this.enabled,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'pattern': pattern,
      'enabled': enabled,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Keyword.fromMap(Map<String, dynamic> map) {
    return Keyword(
      id: map['id'] as String,
      name: map['name'] as String,
      pattern: map['pattern'] as String,
      enabled: map['enabled'] as bool,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
