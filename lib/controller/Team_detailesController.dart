import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:task_app/helper/Api.dart';
import 'package:task_app/model/userModel.dart';
import 'package:task_app/services/AuthService.dart';

class SingleTeamController extends GetxController {
  final int teamId;
  final RxString teamName;
  final RxString teamDescription;
var searchResults = [].obs;
  final nameController = TextEditingController();
  final String baseUrl = "http://172.20.10.2:8000/api";
  final Api api = Api();
  final AuthService auth = Get.find<AuthService>();

  SingleTeamController({
    required this.teamId,
    required String name,
    required String description,
  })  : teamName = name.obs,
        teamDescription = description.obs;

  var members = <TeamUser>[].obs;
  var isLoading = false.obs;
  var memberName = ''.obs;
  var myRole = ''.obs;

  @override
  void onInit() {
    super.onInit();

    if (auth.isLoggedIn) {
      fetchMembers();
    }

    ever<String?>(auth.token, (t) {
      if (t != null && t.isNotEmpty) {
        fetchMembers();
      } else {
        members.clear();
        myRole.value = '';
      }
    });
  }

  Future<void> fetchMembers() async {
    isLoading(true);
    try {
      final token = auth.token.value;
      if (token == null || token.isEmpty) {
        Get.snackbar("Error", "Token not found. Please login again.");
        return;
      }

      final response = await api.get(
        Url: "$baseUrl/team/users/$teamId",
        token: token,
      );

      if (response != null && response["0"] != null) {
        members.value = (response["0"] as List)
            .map((e) => TeamUser.fromJson(e))
            .toList();

        final currentUserId = 1; 
        final me = members.firstWhereOrNull((user) => user.id == currentUserId);
        if (me != null) {
          myRole.value = me.role;
        }
      }
    } catch (e) {
     // Get.snackbar("Error", "Failed to load members");
    } finally {
      isLoading(false);
    }
  }


Future<void> addMemberByName(String name) async {
  if (name.isEmpty) return;

  final token = auth.token.value;
  if (token == null || token.isEmpty) {
    Get.snackbar("Error", "Token not found. Please login again.");
    return;
  }

  try {
    final res = await api.post(
      url: "$baseUrl/team/add",
      body: {
        "team_id": teamId.toString(),
        "user": name,
      },
      token: token,
    );

    final data = jsonDecode(res.body);
    final error = data["0"]?["error"];
    if (error != null && error.isNotEmpty) {
      Get.snackbar("Error", "Member not found");
      return;
    }

    if (res.statusCode == 200 && data["success"] == true) {
      await fetchMembers();
      Get.snackbar("Done", data["0"]?["message"] ?? "Member added");
    } else {
      Get.snackbar("Error", data["0"]?["message"] ?? "Failed to add member");
    }
  } catch (e) {
    Get.snackbar("Error", "Failed to add member");
  }
}

Future<void> leaveTeam() async {
  final token = auth.token.value;

  if (token == null || token.isEmpty) {
    Get.snackbar("Error", "Token not found. Please login again.");
    return;
  }

  try {
    final response = await api.post(
      url: "$baseUrl/team/leave",
      body: {"team_id": teamId.toString()},
      token: token, // <-- هنا نمرر التوكن لدالتك
    );

    if (response.statusCode == 200) {
      Get.back(result: true);
      Get.snackbar("Done", "You left the team");
    } else {
      print("Server error: ${response.statusCode} - ${response.body}");
      Get.snackbar("Error", "Failed to leave the team");
    }
  } catch (e) {
    Get.snackbar("Error", e.toString());
  }
}


  Future<void> kickMember(int userId) async {
    final token = auth.token.value;
    if (token == null || token.isEmpty) {
      Get.snackbar("Error", "Token not found. Please login again.");
      return;
    }

    try {
      isLoading.value = true;

      final response = await api.post(
        url: "$baseUrl/team/kike_out",
        body: {
          "team_id": teamId.toString(),
          "user": userId.toString(),
        },
        token: token,
      );

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result["status"] == true) {
          members.removeWhere((m) => m.id == userId);
          Get.snackbar("Success", "Member removed successfully");
        } else {
          Get.snackbar("Error", result["message"] ?? "Failed to remove member");
        }
      } else {
        Get.snackbar("Error", "Failed with status ${response.statusCode}");
      }
    } catch (e) {
      Get.snackbar("Error", "Something went wrong: $e",
          backgroundColor: Colors.red[100]);
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updateTeamInfo({String? name, String? description}) async {
    final token = auth.token.value;
    if (token == null || token.isEmpty) {
      Get.snackbar("Error", "Token not found. Please login again.");
      return false;
    }

    try {
      isLoading.value = true;

      final Map<String, String> body = {"team_id": teamId.toString()};
      if (name != null && name.isNotEmpty) body["name"] = name;
      if (description != null && description.isNotEmpty) {
        body["description"] = description;
      }

      if (body.length == 1) {
        Get.snackbar("Nothing to update", "No fields were changed");
        return false;
      }

      final response = await api.post(
        url: "$baseUrl/team/update",
        body: body,
        token: token,
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["status"] == true) {
        if (body.containsKey("name")) teamName.value = name!;
        if (body.containsKey("description")) {
          teamDescription.value = description!;
        }
        Get.snackbar("Success", "Team updated");
        return true;
      } else {
        Get.snackbar("Error", data["message"] ?? "Failed to update");
        return false;
      }
    } catch (e) {
      Get.snackbar("Error", e.toString());
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
