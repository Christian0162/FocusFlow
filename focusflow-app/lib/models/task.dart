class Task {
  Task({
    required this.id,
    required this.title,
    this.completed = false,
  });

  final String id;
  final String title;
  bool completed;

  Task copyWith({String? id, String? title, bool? completed}) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      completed: completed ?? this.completed,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'completed': completed,
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    return Task(
      id: rawId is int
          ? rawId.toString()
          : rawId is String
              ? rawId
              : '',
      title: json['title'] as String? ?? '',
      completed: json['completed'] as bool? ?? false,
    );
  }
}
