import 'package:uuid/uuid.dart';

class Assignment {
  final String id;
  String title;
  String subject;
  DateTime dueDate;
  String priority; // 'High', 'Medium', 'Low'
  bool isCompleted;
  String notes;

  Assignment({
    String? id,
    required this.title,
    required this.subject,
    required this.dueDate,
    this.priority = 'Medium',
    this.isCompleted = false,
    this.notes = '',
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'subject': subject,
      'dueDate': dueDate.toIso8601String(),
      'priority': priority,
      'isCompleted': isCompleted,
      'notes': notes,
    };
  }

  factory Assignment.fromMap(Map<String, dynamic> map) {
    return Assignment(
      id: map['id'],
      title: map['title'],
      subject: map['subject'],
      dueDate: DateTime.parse(map['dueDate']),
      priority: map['priority'] ?? 'Medium',
      isCompleted: map['isCompleted'] ?? false,
      notes: map['notes'] ?? '',
    );
  }
}
