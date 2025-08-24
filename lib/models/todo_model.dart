class Todo {
  int? id;
  String title;
  bool isDone;
  DateTime? dueDate;
  int? userId;

  Todo({
    this.id,
    required this.title,
    this.isDone = false,
    this.dueDate,
    this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'isDone': isDone ? 1 : 0,
      'dueDate': dueDate?.toIso8601String(),
      'userId': userId,
    };
  }

  factory Todo.fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map['id'],
      title: map['title'],
      isDone: map['isDone'] == 1,
      dueDate: map['dueDate'] != null ? DateTime.parse(map['dueDate']) : null,
      userId: map['userId'],
    );
  }
}
