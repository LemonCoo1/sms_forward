enum PushStatus { success, failed, retrying }

class PushRecord {
  final String id;
  final String sender;
  final String body;
  final String keyword;
  final PushStatus status;
  final DateTime pushedAt;

  const PushRecord({
    required this.id,
    required this.sender,
    required this.body,
    required this.keyword,
    required this.status,
    required this.pushedAt,
  });

  PushRecord copyWith({
    String? id,
    String? sender,
    String? body,
    String? keyword,
    PushStatus? status,
    DateTime? pushedAt,
  }) {
    return PushRecord(
      id: id ?? this.id,
      sender: sender ?? this.sender,
      body: body ?? this.body,
      keyword: keyword ?? this.keyword,
      status: status ?? this.status,
      pushedAt: pushedAt ?? this.pushedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sender': sender,
      'body': body,
      'keyword': keyword,
      'status': status.name,
      'pushedAt': pushedAt.toIso8601String(),
    };
  }

  factory PushRecord.fromMap(Map<String, dynamic> map) {
    return PushRecord(
      id: map['id'] as String,
      sender: map['sender'] as String,
      body: map['body'] as String,
      keyword: map['keyword'] as String,
      status: PushStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => PushStatus.failed,
      ),
      pushedAt: DateTime.parse(map['pushedAt'] as String),
    );
  }
}
