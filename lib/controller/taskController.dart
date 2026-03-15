import 'dart:convert';
import 'package:get/get.dart';
import 'package:task_app/helper/Api.dart';
import 'package:task_app/model/taskModel.dart';
import 'package:task_app/services/AuthService.dart';

class TaskController extends GetxController {
  final int projectId;
  final Api api = Api();
  final AuthService auth = Get.find<AuthService>();
  final String baseUrl = "http://172.20.10.2:8000/api";

var tasks = <TaskModel>[].obs;
  var isLoadingTasks = false.obs;
  var isCreatingTask = false.obs;

  TaskController({required this.projectId});

  @override
  void onInit() {
    super.onInit();
    if (auth.isLoggedIn) fetchProjectTasks();
  }

Future<void> fetchProjectTasks({String? dueDate, bool all = true}) async {
  final token = auth.token.value;
  if (token == null || token.isEmpty) return;

  try {
    isLoadingTasks(true);

    final response = await api.post(
      url: "$baseUrl/task/get/project_tasks",
      body: {
        "project_id": projectId.toString(),
        if (dueDate != null) "due_date": dueDate,
        "all": all.toString(),
      },
      token: token,
      useJson: false, 
    );

    if (response.statusCode == 404) {
      tasks.clear();
      return; 
    }
print(token);
    final json = jsonDecode(response.body);
    if (response.statusCode == 200 && json["status"] == true) {
      tasks.value = (json["data"] as List)
          .map((taskJson) => TaskModel.fromJson(taskJson))
          .toList();
    } else {
      tasks.clear(); 
      Get.snackbar("Error", json["message"] ?? "Failed to fetch tasks");
    }
  } catch (e) {
    tasks.clear();
  } finally {
    isLoadingTasks(false);
  }
}

Future<void> createTask({
  required String content,
  String? userName, 
  String? dueDate,
  List<Map<String, dynamic>>? dependencies,
}) async {
  if (content.isEmpty) {
    Get.snackbar("Error", "Task content is required");
    return;
  }

  final token = auth.token.value;
  if (token == null || token.isEmpty) return;

  try {
    isCreatingTask(true);

    final body = {
      "content": content,
      "project_id": projectId,
      if (userName != null && userName.isNotEmpty) "user_name": userName,
      if (dueDate != null && dueDate.isNotEmpty) "due_date": dueDate,
      if (dependencies != null && dependencies.isNotEmpty)
        "dependencies": dependencies,
    };

    final response = await api.post(
      url: "$baseUrl/task/create",
      body: body,
      token: token,
    );

    final json = jsonDecode(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      Get.snackbar("Success", "Task created successfully");
      await fetchProjectTasks();
    } else {
      Get.snackbar("Error", json["message"] ?? "Failed to create task");
    }
  } catch (e) {
    Get.snackbar("Sorry","This feature only for admin");
  } finally {
    isCreatingTask(false);
  }
}

}
