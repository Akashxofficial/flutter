class SavedMaterial {
  final String id;
  final String userId;
  final String type; // 'note', 'revision', 'timetable', 'test'
  final String title;
  final String content;
  final DateTime createdAt;

  SavedMaterial({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.content,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'type': type,
        'title': title,
        'content': content,
        'createdAt': createdAt.toIso8601String(),
      };

  factory SavedMaterial.fromJson(Map<String, dynamic> json) => SavedMaterial(
        id: json['id'] as String,
        userId: json['userId'] as String,
        type: json['type'] as String,
        title: json['title'] as String,
        content: json['content'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
