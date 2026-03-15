import 'dart:convert';
import 'package:get/get.dart';
import 'package:task_app/helper/Api.dart';
import 'package:task_app/model/teamsModel.dart';
import 'package:task_app/services/AuthService.dart';

class TeamController extends GetxController {
  var teams = <Team>[].obs;
  var isLoading = false.obs;

  final Api api = Api();
  final String baseUrl = "http://172.20.10.2:8000/api";
  final AuthService auth = Get.find<AuthService>(); 

  @override
  void onInit() {
    super.onInit();

    if (auth.isLoggedIn) {
      fetchTeams();
    }
    ever<String?>(auth.token, (t) {
      if (t != null && t.isNotEmpty) {
        fetchTeams();
      } else {
        teams.clear();
      }
    });
  }

  Future<void> fetchTeams() async {
    isLoading(true);
    try {
      final token = auth.token.value;
      if (token == null || token.isEmpty) {
        Get.snackbar('Error', 'Token not found. Please login again.');
        return;
      }

      var response = await api.get(
        Url: "$baseUrl/user/teams",
        token: token,
      );

      print("Teams response: $response");

      var teamList = response['data'];
      if (teamList != null && teamList is List) {
        teams.assignAll(teamList.map((e) => Team.fromJson(e)).toList());
      } else {
        teams.clear();
      }
    } catch (e) {
      print("fetchTeams error: $e");
    } finally {
      isLoading(false);
    }
  }

  Future<void> createTeam({
    required String name,
    required String description,
    List<String>? userNames,
  }) async {
    final token = auth.token.value;
    if (token == null || token.isEmpty) {
      Get.snackbar('Error', 'Token not found. Please login again.');
      return;
    }

    var body = {
      "name": name,
      "description": description,
    };

    if (userNames != null && userNames.isNotEmpty) {
      body["user_name"] = userNames.join(',');
    }

    try {
      final response = await api.post(
        url: "$baseUrl/team/create",
        body: body,
        token: token,
      );

      print("Create team response: ${response.body}");

      final responseData = jsonDecode(response.body);
      if (responseData['created'] == true) {
        await fetchTeams(); 
        Get.back();
        Get.snackbar("Done", "Team created");
      } else {
        Get.snackbar("Error", "Team creation failed.");
      }
    } catch (e) {
      print("createTeam error: $e");
      Get.snackbar("Error", "Failed to connect to the server");
    }
  }

  void updateTeamManually({
    required int teamId,
    required String newName,
    required String newDescription,
  }) {
    final index = teams.indexWhere((team) => team.id == teamId);
    if (index != -1) {
      final oldTeam = teams[index];
      teams[index] = Team(
        id: oldTeam.id,
        name: newName,
        description: newDescription,
        image: oldTeam.image,
      );
      teams.refresh();
    }
  }
}
