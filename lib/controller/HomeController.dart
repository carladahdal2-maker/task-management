import 'dart:convert';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:task_app/helper/Api.dart';
import 'package:task_app/model/taskModel.dart';
import 'package:task_app/services/AuthService.dart';

class HomeController extends GetxController {
  final Api api = Api();
  final AuthService auth = Get.find<AuthService>();
  final String baseUrl = "http://172.20.10.2:8000/api";

  var tasks = <TaskModel>[].obs;
  var isLoadingTasks = false.obs;
  var isAddingTask = false.obs;

  @override
  void onInit() {
    super.onInit();
    if (auth.isLoggedIn) fetchUserTasks();
  }

  Future<void> fetchUserTasks({bool all = true}) async {
    final token = auth.token.value;
    if (token == null || token.isEmpty) return;

    try {
      isLoadingTasks(true);

      final response = await api.post(
        url: "$baseUrl/task/get_user_task",
        body: {
          "all": all.toString(),
        },
        token: token,
        useJson: false, 
      );

      if (response.statusCode == 404) {
        tasks.clear();
        return;
      }
if (response.statusCode == 401) {
  final auth = Get.find<AuthService>();
  auth.clearToken();
}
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
      Get.snackbar("Error", "Something went wrong: $e");
    } finally {
      isLoadingTasks(false);
    }
  }
 Future<void> addTask(String content, [String? dueDate]) async {
  final token = auth.token.value;
  if (token == null || token.isEmpty) return;

  try {
    isAddingTask(true);

    final body = {"content": content};

    if (dueDate != null && dueDate.isNotEmpty) {
      try {
        final parsed = DateTime.parse(dueDate); 
        body["due_date"] = DateFormat('yyyy/MM/dd').format(parsed);
      } catch (_) {
        body["due_date"] = dueDate;
      }
    }

    final response = await api.post(
      url: "$baseUrl/user/task/create",
      body: body,
      token: token,
    );

    final json = jsonDecode(response.body);

    if (response.statusCode == 200 && json["status"] == true) {
      Get.snackbar("Success", "Task created successfully");

      tasks.insert(0, TaskModel.fromJson(json["data"]));
    } else {
      Get.snackbar("Error", json["message"] ?? "Failed to create task");
    }
  } catch (e) {
    Get.snackbar("Error", "Something went wrong: $e");
  } finally {
    isAddingTask(false);
  }
}
}