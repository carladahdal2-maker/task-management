import 'dart:convert';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:task_app/controller/HomeController.dart';
import 'package:task_app/helper/Api.dart';
import 'package:task_app/model/taskModel.dart';
import 'package:task_app/services/AuthService.dart';
class Mytaskcontroller extends GetxController {

  final String apiUrl = "http://172.20.10.2:8000/api";
  final Api api = Api();
  final AuthService auth = Get.find<AuthService>();
  final HomeController homeController = Get.find<HomeController>();
  final RxBool isLoading = false.obs;
  final RxInt taskId = 0.obs;
  final RxString content = ''.obs;
  final RxString status = ''.obs;
  final RxString priority = ''.obs;
  final RxString dueDate = ''.obs;
  final RxString endAt = ''.obs;
  final RxInt userId = 0.obs;
  var tasks = <TaskModel>[].obs;
  final Rx<TaskModel?> task = Rx<TaskModel?>(null);

Future<void> fetchdetails(TaskModel t) async {
  final token = auth.token.value;
  task.value = t;  
  taskId.value   = t.id;
  content.value  = t.content;
  status.value   = t.status;
  priority.value = t.priority;
  dueDate.value  = t.dueDate != null ? DateFormat('d-M-yyyy').format(t.dueDate!) : '';
  endAt.value    = t.endAt != null ? DateFormat('d-M-yyyy').format(t.endAt!) : '';

  if (token == null || token.isEmpty) return;

  try {
    isLoading(true);
print(token);
    final response = await api.post(
      url: "$apiUrl/task/get/personal",
      body: {"task_id": t.id.toString()},
      token: token,
      useJson: true,
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      if (decoded is List && decoded.isNotEmpty) {
        final data = decoded[0]; 

       DateTime? tryParseDate(String? dateStr) {
  if (dateStr == null || dateStr.isEmpty) return null;
  try {
    if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(dateStr)) {
      return DateFormat("yyyy-MM-dd").parse(dateStr);
    }
    if (RegExp(r'^\d{2}/\d{2}/\d{2}$').hasMatch(dateStr)) {
      return DateFormat("dd/MM/yy").parse(dateStr);
    }
    if (RegExp(r'^\d{2}/\d{2}/\d{4}$').hasMatch(dateStr)) {
      return DateFormat("dd/MM/yyyy").parse(dateStr);
    }
  } catch (_) {
    return null;
  }
  return null;
}


        task.value = TaskModel(
          id: data["id"],
          userId: data["user_id"],
          content: data["content"] ?? "",
          startAt: tryParseDate(data["start_at"]),
          endAt: tryParseDate(data["end_at"]),
          priority: data["priority"] ?? "",
          dueDate: tryParseDate(data["due_date"]),
          status: data["status"] ?? "",
          createdAt: tryParseDate(data["created_at"]),
          updatedAt: tryParseDate(data["updated_at"]),
        );

        taskId.value   = task.value!.id;
        userId.value   = task.value!.userId!;
        content.value  = task.value!.content;
        status.value   = task.value!.status;
        priority.value = task.value!.priority;
        dueDate.value  = task.value!.dueDate != null
            ? DateFormat('d-M-yyyy').format(task.value!.dueDate!)
            : '';
        endAt.value    = task.value!.endAt != null
            ? DateFormat('d-M-yyyy').format(task.value!.endAt!)
            : '';
      }
    }
  } catch (_) {
  } finally {
    isLoading(false);
  }
}

  Future<void> deleteTask(int taskId) async {
    try {
      final token = auth.token.value;
      if (token == null || token.isEmpty) {
        Get.snackbar('Error', 'Token not found. Please login again.');
        return;
      }

      final response = await api.post(
        url: "$apiUrl/delete/user/task",
        body: {"task_id": taskId.toString()},
        token: token,
        useJson: true,
      );

      final decoded = jsonDecode(response.body);
      if (decoded["status"] == true) {
        Get.snackbar('Success', decoded["message"] ?? "Task deleted successfully");

        await homeController.fetchUserTasks(all: true);

        Get.offAllNamed('/home'); // تأكد أن المسار موجود
      } else {
        Get.snackbar('Error', decoded["message"] ?? "Failed to delete task");
      }
    } catch (e) {
      Get.snackbar('Error', "Something went wrong: $e");
    }
  }

Future<void> startTask(int taskId) async {
  try {
    status.value = "in_progress";

    final auth = Get.find<AuthService>();
    final token = auth.token.value;

    print("🚀 Sending request to start task: $taskId");
    print("🚀 Using token: $token");

    final response = await api.post(
      url: "$apiUrl/task/start",
      body: {"task_id": taskId.toString()},
      token: token,
      useJson: false,
    );

    print("📩 Status Code: ${response.statusCode}");
    print("📩 Response Body: ${response.body}");

    final data = jsonDecode(response.body);

    if (data["status"] == true) {
            await homeController.fetchUserTasks();
      Get.snackbar("Success", "Task started successfully",
         );
    } else {
      status.value = "todo";
      print("❌ Backend Error: ${data["message"]}");
      Get.snackbar("Error", data["message"] ?? "Failed to start task",
         );
    }
  } catch (e, stack) {
    status.value = "todo";
    print("❌ Exception in startTask: $e");
    print(stack);
    Get.snackbar("Error", e.toString());
  }
}
Future<void> finishTask(int taskId) async {
    try {
      final token = Get.find<AuthService>().token.value;

      if (token == null || token.isEmpty) {
        Get.snackbar("Error", "Token not found",
            snackPosition: SnackPosition.BOTTOM);
        return;
      }

      final response = await Api().post(
        url: "$apiUrl/task/finish",
        body: {
          "task_id": taskId.toString(),
        },
        token: token,
        useJson: false, 
      );

      final data = jsonDecode(response.body);

      if (data["status"] == true) {
        status.value = "finished";
      await homeController.fetchUserTasks();
        Get.snackbar("Success", "Task finished successfully",
           );
      } else {
        Get.snackbar("Error", data["message"] ?? "Failed to finish task",
           );
      }
    } catch (e) {
      Get.snackbar("Error", "An error occurred: $e",
         );
    }
  }

String? formatDateForBackend(String? input) {
  if (input == null || input.isEmpty) return null;
  try {
    final cleaned = input.replaceAll("-", "/").replaceAll(".", "/");
    final parsed = DateFormat('dd/MM/yy').parseStrict(cleaned);
    return DateFormat('MM/dd/yy').format(parsed);
  } catch (e) {
    print("❌ Invalid date format for backend: $input");
    return null;
  }
}
Future<void> updateTask({
  String? content,
  String? dueDate,
  String? endAt,
  String? priority,
  String? status,
}) async {
  final token = auth.token.value;
  final t = task.value;

  if (t == null || token == null || token.isEmpty) return;

  try {
    isLoading(true);

    String? formatDateForBackend(String? dateStr) {
      if (dateStr == null || dateStr.isEmpty) return null;
      try {
        final parsed = DateFormat('dd/MM/yy').parse(dateStr);
        return DateFormat('yyyy/MM/dd').format(parsed);
      } catch (_) {
        return null;
      }
    }

    DateTime? tryParseDate(String? dateStr) {
      if (dateStr == null || dateStr.isEmpty) return null;
      try {
        if (dateStr.contains('/')) {
          return DateFormat('yyyy/MM/dd').parse(dateStr);
        } else if (dateStr.contains('-')) {
          return DateFormat('yyyy-MM-dd').parse(dateStr);
        }
      } catch (_) {}
      return null;
    }

    String? formattedDueDate = formatDateForBackend(dueDate);
    String? formattedEndAt   = formatDateForBackend(endAt);

    final body = {
      "task_id": t.id.toString(),
      if (content != null && content.isNotEmpty) "content": content,
      if (formattedDueDate != null) "due_date": formattedDueDate,
      if (formattedEndAt != null) "end_at": formattedEndAt,
      if (priority != null && priority.isNotEmpty) "priority": priority,
      if (status != null && status.isNotEmpty) "status": status,
    };

    print("📤 Final Update payload: $body");

    final response = await api.post(
      url: "$apiUrl/update/user/task",
      body: body,
      token: token,
      useJson: false,
    );

    print("📥 Update response: ${response.body}");
    final json = jsonDecode(response.body);

    if (response.statusCode == 200 && json["status"] == true) {
      final data = json["data"];

      final updated = TaskModel(
        id: t.id,
        userId: t.userId,
        content: content ?? t.content,
        dueDate: tryParseDate(data["due_date"]) ?? t.dueDate,
        endAt: tryParseDate(data["end_at"]) ?? t.endAt,
        priority: priority ?? t.priority,
        status: status ?? t.status,
      );

      task.value = updated;

      this.content.value  = updated.content;
      this.status.value   = updated.status;
      this.priority.value = updated.priority;
      this.dueDate.value  = updated.dueDate != null
          ? DateFormat('dd/MM/yy').format(updated.dueDate!)
          : '';
      this.endAt.value    = updated.endAt != null
          ? DateFormat('dd/MM/yy').format(updated.endAt!)
          : '';

      int index = tasks.indexWhere((e) => e.id == updated.id);
      if (index != -1) tasks[index] = updated;

      await homeController.fetchUserTasks();
      Get.snackbar("Success", json["message"] ?? "Task updated successfully");
      Get.back(result: true);
      await homeController.fetchUserTasks(); 
await fetchdetails(updated);           

    } else {
      Get.snackbar("Error", json["message"] ?? "Failed to update task");
    }
  } catch (e) {
    Get.snackbar("Error", "Something went wrong: $e");
  } finally {
    isLoading(false);
  }
}

}