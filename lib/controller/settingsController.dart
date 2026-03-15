import 'dart:convert';
import 'package:get/get.dart';
import 'package:task_app/helper/Api.dart';
import 'package:task_app/services/AuthService.dart';
import 'package:http/http.dart' as http;

class SettingsController extends GetxController {
  var name = ''.obs;
  var email = ''.obs;
  var isLoading = false.obs;

  final String baseUrl = "http://172.20.10.2:8000/api";
  final AuthService auth = Get.find<AuthService>();

  @override
  void onInit() {
    super.onInit();
    if (auth.isLoggedIn) {
      fetchProfile();
    }
    ever<String?>(auth.token, (t) {
      if (t != null && t.isNotEmpty) {
        fetchProfile();
      } else {
        name.value = '';
        email.value = '';
      }
    });
  }

  Future<void> fetchProfile() async {
    isLoading.value = true;
    try {
      final token = auth.token.value;
      if (token == null || token.isEmpty) {
        Get.snackbar('Error', 'Token not found. Please login again.');
        return;
      }

      var api = Api();
      var data = await api.get(
        Url: "$baseUrl/user/profile",
        token: token,
      );

      name.value = data["name"] ?? "";
      email.value = data["email"] ?? "";

    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateProfile({required String newName}) async {
    isLoading.value = true;
    try {
      final token = auth.token.value;
      if (token == null || token.isEmpty) {
        Get.snackbar('Error', 'Token not found. Please login again.');
        return;
      }

      var url = "$baseUrl/user/update";
      var request = http.MultipartRequest('POST', Uri.parse(url));
      request.fields['name'] = newName;
      request.headers['Authorization'] = 'Bearer $token';

      var response = await request.send();
      var responseBody = await response.stream.bytesToString();
      var data = jsonDecode(responseBody);

      if (response.statusCode == 200) {
        name.value = newName; // تحديث الاسم في الواجهة
        Get.snackbar('Success', 'Profile updated successfully');
      } else {
        Get.snackbar('Error', data["message"] ?? 'Failed to update profile');
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

Future<void> logout() async {
  try {
    isLoading.value = true;

    final token = auth.token.value;
    if (token == null || token.isEmpty) {
      await auth.clearToken();
      Get.offAllNamed("/signin");
      return;
    }

    var api = Api();
    var response = await api.get(
      Url: "$baseUrl/user/logout",
      token: token,
    );

    print("Logout Response (Map): $response");

    await auth.clearToken();
    Get.offAllNamed("/signin");

    if (response["message"] == "logout successful") {
      Get.snackbar("Done", "You logged out");
    } else {
      print("Failed to logout: ${response['message'] ?? 'Unknown error'}");
    }
  } catch (e) {
    print("Logout Exception: $e");
    await auth.clearToken();
    Get.offAllNamed("/signin");
  } finally {
    isLoading.value = false;
  }
}


}