import 'package:intl/intl.dart';
import 'package:task_app/model/projectModel.dart';

class TaskModel {
  final int id;
  final String content;
  final String status;
  final String priority;
  final int? userId; 
  final int? projectId;
  final Project? project; 
  final DateTime? dueDate;
  final DateTime? startAt;
  final DateTime? endAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  TaskModel({
    required this.id,
    required this.content,
    required this.status,
    required this.priority,
    this.userId,
    this.projectId,
    this.project,
    this.dueDate,
    this.startAt,
    this.endAt,
    this.createdAt,
    this.updatedAt,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(String? dateStr) {
      if (dateStr == null || dateStr.isEmpty) return null;
      try {
        final parts = dateStr.split('/');
        if (parts.length == 3) {
          final day = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          var year = int.parse(parts[2]);
          if (year < 100) year += 2000;
          return DateTime(year, month, day);
        }
      } catch (_) {}
      return null;
    }

    Project? project;
    if (json['project_id'] != null) {
      project = Project(
        id: json['project_id'],
        name: json['project_name'] ?? 'Unknown',
        description: json['project_description'],
      );
    }

    return TaskModel(
      id: json['id'],
      content: json['content'] ?? '',
      status: json['status'] ?? 'todo',
      priority: json['priority'] ?? 'medium',
      userId: json['user_id'],
      projectId: json['project_id'],
      project: project,
      dueDate: parseDate(json['due_date']),
      startAt: parseDate(json['start_at']),
      endAt: parseDate(json['end_at']),
      createdAt: parseDate(json['created_at']),
      updatedAt: parseDate(json['updated_at']),
    );
  }
  String get formattedDueDate =>
      dueDate != null ? DateFormat('dd/MM/yy').format(dueDate!) : '-';
}
