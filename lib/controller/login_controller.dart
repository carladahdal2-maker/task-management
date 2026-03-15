import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:task_app/helper/Api.dart';
import 'package:task_app/screens/home.dart';
import 'package:task_app/services/AuthService.dart';
class LoginController extends GetxController {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final RxBool isLoading = false.obs;
  final RxBool obscureText = true.obs;

  final AuthService auth = Get.find<AuthService>();

  Future<void> signIn() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      Get.snackbar('Error', 'Please fill in all fields');
      return;
    }

    try {
      isLoading.value = true;
      print("Sending login request...");

      final api = Api();
      final response = await api.post(
        url: "http://172.20.10.2:8000/api/user/login",
        body: {
          "email": emailController.text,
          "password": passwordController.text,
        },
        token: null, // تسجيل الدخول لا يحتاج توكن
      );

      print("Raw Response Body: ${response.body}");

 if (response.statusCode == 403) {
Get.snackbar("Can't login", "this account has been blocked");        }

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["token"] != null) {
          String token = data["token"];
          await auth.saveToken(token); 
          print("🔑 Token saved: $token");

          Get.offAll(() => Home());
        } else {
          print("Login Failed - response: $data");
          Get.snackbar('Login Failed', 'Invalid credentials');
        }
      } else {
        print("Server error: ${response.statusCode} - ${response.body}");
      //  Get.snackbar('Error', 'Server error: ${response.statusCode}');
      }
    } catch (e) {
      print("Exception: $e");
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
