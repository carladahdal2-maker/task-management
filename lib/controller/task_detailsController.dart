import 'dart:convert';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:task_app/controller/Team_detailesController.dart';
import 'package:task_app/controller/taskController.dart';
import 'package:task_app/helper/Api.dart';
import 'package:task_app/model/comment.dart';
import 'package:task_app/model/taskModel.dart';
import 'package:task_app/services/AuthService.dart';
class TaskDetailsController extends GetxController {
  final Api api = Api();
  final AuthService auth = Get.find<AuthService>();
  final SingleTeamController teamController = Get.find<SingleTeamController>();

  final TaskController taskcontroller = Get.find<TaskController>();
  final Rx<TaskModel?> task = Rx<TaskModel?>(null);
  final RxBool isLoading = false.obs;
  final RxString status = ''.obs;

    final String baseUrl = "http://172.20.10.2:8000/api";
    var comments = <Comment>[].obs;
    RxBool isAdmin = false.obs;

Future<void> assignUser(int taskId, String username) async {
  final token = auth.token.value;

  if (token == null || token.isEmpty) {
    Get.snackbar("Error", "Token not found");
    return;
  }

  try {
    isLoading(true);

    final response = await api.post(
      url: "$baseUrl/task/assign",
      body: {
        "task_id": taskId.toString(),
        "user": username,
      },
      token: token,
      useJson: false,
    );

    final data = jsonDecode(response.body);
    final message = _extractMessage(data["message"], fallback: "Failed to assign user");

    if (data["status"] == true) {
      // Refresh task details
      await loadTask(task.value!);

      Get.snackbar("Success", message);
    } else {
      Get.snackbar("Sorry", message);
    }
  } catch (e) {
    Get.snackbar("Error", e.toString());
  } finally {
    isLoading(false);
  }
}

/// Add dependency
Future<void> addDependency({
  required int taskId,
  required int dependencyId,
  required String type,
}) async {
  final token = auth.token.value;

  if (token == null || token.isEmpty) return;

  try {
    isLoading(true);

    final response = await api.post(
      url: "$baseUrl/task/add/dep",
      body: {
        "task_id": taskId.toString(),
        "dependency_id": dependencyId.toString(),
        "type": type,
      },
      token: token,
      useJson: false,
    );
    if ([200, 201, 409].contains(response.statusCode)) {
      final json = jsonDecode(response.body);

      if (json["status"] == true) {
        Get.snackbar("Success", json["message"] ?? "Dependency added");
      } else {
        Get.snackbar("Error", json["message"] ?? "Failed to add dependency");
      }
    } else {
      Get.snackbar("Error", "Request failed with ${response.statusCode}");
    }
  } catch (e) {
    Get.snackbar("Error", "Something went wrong: $e");
  } finally {
    isLoading(false);
  }
}


  String get assignedName {
  final userId = task.value?.userId;
  if (userId == null) return "Not assigned";

  if (teamController.members.isEmpty) return "Loading...";

  final user = teamController.members.firstWhereOrNull(
      (u) => u.id.toString() == userId.toString()
  );
  if (user != null) return "${user.name} ${user.lastName}";
  return "User #$userId";
}


Future<void> loadTask(TaskModel t) async {
  final token = auth.token.value;
  task.value = t; 
  if (token == null || token.isEmpty) return;

  try {
    isLoading(true);

    final response = await api.post(
      url: "$baseUrl/task/get",
      body: {"task_id": t.id},
      token: token,
      useJson: false,
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json["status"] == true) {
        final data = json["data"];

        DateTime? parseDate(String? dateStr) {
          if (dateStr == null || dateStr.isEmpty) return null;
          try {
            final dt = DateTime.parse(dateStr);
            return dt; 
          } catch (_) {
            return null;
          }
        }

        task.value = TaskModel(
          id: data['id'],
          content: data['content'] ?? '',
          status: data['status'] ?? 'todo',
          priority: data['priority'] ?? 'medium',
          userId: data['user_id'],
          projectId: data['project_id'],
          project: t.project,
          dueDate: parseDate(data['due_date']),
          startAt: parseDate(data['start_at']),
          endAt: parseDate(data['end_at']),
        createdAt: parseDate(data['created_at']),
          updatedAt: parseDate(data['updated_at']),
        );
      }
    }
  } catch (_) {
  } finally {
    isLoading(false);
  }

  await loadComments();
}

/// Delete task
Future<void> deleteTask(int id) async {
  final token = auth.token.value;
  final t = task.value;

  if (t == null || token == null || token.isEmpty) return;

  try {
    isLoading(true);

    final response = await api.post(
      url: "$baseUrl/task/delete",
      body: {"task_id": t.id},
      token: token,
      useJson: false,
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json["status"] == true) {
        final taskController = Get.find<TaskController>();
        taskController.tasks.removeWhere((element) => element.id == t.id);

        Get.back(); 
        Get.snackbar("Success", "Task deleted successfully");
      } else {
        Get.snackbar("Error", json["message"] ?? "Failed to delete task");
      }
    } else {
      Get.snackbar("Sorry","This feature only for admin");
    }
  } catch (e) {
    Get.snackbar("Error", "Something went wrong: $e");
  } finally {
    isLoading(false);
  }
}

  /// Load comments
  Future<void> loadComments() async {
    final token = auth.token.value;
    final t = task.value;
    if (t == null || token == null || token.isEmpty) return;

    try {
      final response = await api.post(
        url: "$baseUrl/task/get/comment",
        body: {"task_id": t.id},
        token: token,
        useJson: false,
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json["succcess"] == true || json["success"] == true) { 
          comments.value = (json["comments"] as List)
              .map((c) => Comment.fromJson(c))
              .toList();
        } else {
          comments.clear();
        }
      }
    } catch (_) {
      comments.clear();
    }
  }

  /// Add comment
  Future<void> addComment(String content) async {
    final token = auth.token.value;
    final t = task.value;
    if (t == null || token == null || token.isEmpty) return;

    try {
      final response = await api.post(
        url: "$baseUrl/task/add/comment",
        body: {"task_id": t.id, "content": content},
        token: token,
        useJson: false,
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json["status"] == true) {
          Get.snackbar("Success", "Comment added successfully");
          await loadComments(); 
        } else {
          Get.snackbar("Error", json["message"] ?? "Failed to add comment");
        }
      } else {
        Get.snackbar("Error", "Failed to add comment: ${response.statusCode}");
      }
    } catch (e) {
      Get.snackbar("Error", "Something went wrong: $e");
    }
  }
String? formatDate(String? dateStr) {
  if (dateStr == null || dateStr.isEmpty) return null;
  try {
    final parsed = DateFormat('dd/MM/yyyy').parse(dateStr);
    return DateFormat('yyyy/MM/dd').format(parsed);
  } catch (_) {
    return null;
  }
}
Future<void> updateTask({
  String? content,
  String? dueDate, 
  String? priority,
  String? status,
}) async {
  final token = auth.token.value;
  final t = task.value;

  if (t == null || token == null || token.isEmpty) return;

  final currentUserId = t.userId;
  if (t.userId != currentUserId) {
    Get.snackbar("Permission Denied", "You are not allowed to update this task");
    return;
  }

  try {
    isLoading(true);

    Map<String, dynamic> body = {
      "task_id": t.id.toString(),
      "user_id": t.userId.toString(),
      if (content != null && content.isNotEmpty) "content": content,
      if (dueDate != null) "due_date": formatDate(dueDate),
      if (priority != null) "priority": priority,
      if (status != null) "status": status,
    };

    print("Update payload: $body");

    final response = await api.post(
      url: "$baseUrl/task/update",
      body: body,
      token: token,
      useJson: false,
    );

    print("Update response: ${response.body}");

    final json = jsonDecode(response.body);
    if (response.statusCode == 200 && json["status"] == true) {
      task.value = TaskModel(
        id: t.id,
        userId: t.userId,
        content: content ?? t.content,
        dueDate: dueDate != null
            ? DateFormat('dd/MM/yyyy').parse(dueDate)
            : t.dueDate,
        priority: priority ?? t.priority,
        status: status ?? t.status,
        startAt: t.startAt,
        endAt: t.endAt,
        createdAt: t.createdAt,
        updatedAt: t.updatedAt,
        projectId: t.projectId,
        project: t.project,
      );

      Get.snackbar("Success", "Task updated successfully");
    } else {
      Get.snackbar("Error", json["message"] ?? "Failed to update task");
    }
  } catch (e) {
    Get.snackbar("Error", "Something went wrong: $e");
  } finally {
    isLoading(false);
  }
}


// 🚀 Start Task
Future<void> startTaskTeam(int taskId) async {
  try {
    status.value = "in_progress";
    final auth = Get.find<AuthService>();
    final token = auth.token.value;

    final response = await api.post(
      url: "$baseUrl/task/start",
      body: {"task_id": taskId.toString()},
      token: token,
      useJson: false,
    );

    final data = jsonDecode(response.body);
    final message = _extractMessage(data["message"], fallback: "Failed to start task");

    if (data["status"] == true) {
      task.update((t) {
        status("in_progress");
      });

      await loadTask(task.value!);
      await taskcontroller.fetchProjectTasks();

      Get.snackbar("Success", message);
    } else {
      status.value = "todo";
      Get.snackbar("Sorry", message);
    }
  } catch (e) {
    status.value = "todo";
    Get.snackbar("Sorry", e.toString());
  }
}
//finish
Future<void> finishTask(int taskId) async {
  try {
    if (status.value != "in_progress") {
      Get.snackbar("Sorry", "You cannot finish a task before it is started");
      return;
    }

    status.value = "finished"; 

    final auth = Get.find<AuthService>();
    final token = auth.token.value;

    if (token == null || token.isEmpty) {
      status.value = "in_progress"; 
      Get.snackbar("Error", "Token not found");
      return;
    }

    final response = await api.post(
      url: "$baseUrl/task/finish",
      body: {"task_id": taskId.toString()},
      token: token,
      useJson: false,
    );

    final data = jsonDecode(response.body);
    final message = _extractMessage(data["message"], fallback: "Failed to finish task");

    if (data["status"] == true) {
      task.update((t) {
        status("finished");
      });

      await taskcontroller.fetchProjectTasks();
      await loadTask(task.value!);

      Get.snackbar("Success", message);
    } else {
      status.value = "in_progress"; 
      Get.snackbar("Sorry", message);
    }
  } catch (e) {
    status.value = "in_progress";
    Get.snackbar("Sorry", e.toString());
  }
}

String _extractMessage(dynamic msg, {String fallback = "Something went wrong"}) {
  if (msg == null) return fallback;
  if (msg is String) return msg;
  if (msg is List) return msg.join("\n");
  return msg.toString();
}

}