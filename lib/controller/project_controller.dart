import 'dart:convert';
import 'package:get/get.dart';
import 'package:task_app/helper/Api.dart';
import 'package:task_app/services/AuthService.dart';

class ProjectController extends GetxController {
  final int teamId;
  final Api api = Api();
  final AuthService auth = Get.find<AuthService>();
  final String baseUrl = "http://172.20.10.2:8000/api";
  var isDeletingProject = false.obs;
  var teamProjects = [].obs;
  var isProjectsLoading = false.obs;

  ProjectController({required this.teamId});

  @override
  void onInit() {
    super.onInit();
    if (auth.isLoggedIn) fetchTeamProjects();

    ever<String?>(auth.token, (t) {
      if (t != null && t.isNotEmpty) {
        fetchTeamProjects();
      } else {
        teamProjects.clear();
      }
    });
  }

  Future<void> fetchTeamProjects() async {
    final token = auth.token.value;
    if (token == null || token.isEmpty) return;

    isProjectsLoading(true);
    try {
      final response = await api.post(
        url: "$baseUrl/project/get_team_projects",
        body: {"team_id": teamId.toString()},
        token: token,
      );

      final json = jsonDecode(response.body);
      if (json != null && json["status"] == true) {
        if (json["data"] is Map<String, dynamic>) {
          final data = json["data"] as Map<String, dynamic>;
          final validEntries = data.entries.where((e) => e.value is Map);

          final newProjects = validEntries.map((e) {
            final projectData = e.value as Map;
            return {
              "id": projectData["id"],      
              "name": projectData["name"],
              "priority": projectData["priority"],
            };
          }).toList();

          teamProjects.assignAll(newProjects);
          for (var project in newProjects) {
            print("Project ID: ${project["id"]}, "
                "Name: ${project["name"]}, "
                "Priority: ${project["priority"]}");
          }
        } else {
          teamProjects.clear();
        }
      } else {
        final message = (json?["message"] ?? "").toString().toLowerCase();
        if (message.contains("not found projects")) {
          teamProjects.clear();
        } else {
          teamProjects.clear();
          Get.snackbar("Error", json?["message"] ?? "Failed to load projects");
        }
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to fetch projects: $e");
      teamProjects.clear();
    } finally {
      isProjectsLoading(false);
    }
  }

  Future<void> createProject(String name) async {
    if (name.isEmpty) {
      Get.snackbar("Error", "Project name is required");
      return;
    }

    final token = auth.token.value;
    if (token == null || token.isEmpty) return;

    try {
      isProjectsLoading(true);

      final response = await api.post(
        url: "$baseUrl/project/create",
        body: {"name": name, "team_id": teamId.toString()},
        token: token,
      );

      final json = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.snackbar("Success", "Project created successfully");
        await fetchTeamProjects();
      } else {
        Get.snackbar("Error", json["message"] ?? "Failed to create project");
      }
    } catch (e) {
      Get.snackbar("Sorry you can't", "This feature only for admin");
    } finally {
      isProjectsLoading(false);
    }
  }

  Future<void> deleteProject({
    required String teamId,
    required String projectId,
  }) async {
    print("Attempting to delete project. ProjectID: $projectId, TeamID: $teamId");
    final token = auth.token.value;
    if (token == null || token.isEmpty) {
      Get.snackbar("Error", "Authentication token not found.");
      return;
    }

    isDeletingProject(true);
    try {
      final response = await api.post(
        url: "$baseUrl/project/delete",
        body: {
          "team_id": teamId,
          "project_id": projectId,
        },
        token: token,
      );

      print("API Response Status Code: ${response.statusCode}");
      print("API Response Body: ${response.body}");

      final json = jsonDecode(response.body);

      if (json != null && json["status"] == true) {
        Get.snackbar("Success", json["message"] ?? "Project deleted successfully");
        await fetchTeamProjects();
        
      } else {
        Get.snackbar("Error", json?["message"] ?? "Failed to delete project");
      }
    } catch (e) {
      Get.snackbar("Error", "An error occurred: $e");
    } finally {
      isDeletingProject(false);
    }
  }

  Future<void> editProjectName(String projectId, String newName) async {
    final token = auth.token.value;
    if (token == null || token.isEmpty) {
      Get.snackbar("Error", "Token not found. Please login again.");
      return;
    }

    try {
      isProjectsLoading(true);

      final response = await api.post(
        url: "$baseUrl/project/update",
        body: {
          "project_id": int.tryParse(projectId) ?? projectId,
          "name": newName,
        },
        token: token,
        useJson: true,
      );

      print("EDIT Project Status: ${response.statusCode}");
      print("EDIT Project Body: ${response.body}");

      final decoded = jsonDecode(response.body);
      final message = decoded["message"] ?? "Unknown error occurred";

      if (response.statusCode == 200) {
        Get.snackbar("Success", message);
        await fetchTeamProjects();
      } else {
        Get.snackbar("Error", message);
      }
    } catch (e) {
      Get.snackbar("Error", "An unexpected error occurred: $e");
    } finally {
      isProjectsLoading(false);
    }
  }
}
