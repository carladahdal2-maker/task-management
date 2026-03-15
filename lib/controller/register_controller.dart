import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:task_app/helper/Api.dart';
import 'package:task_app/services/AuthService.dart';
class RegisterController extends GetxController {
  final TextEditingController firstnameController = TextEditingController();
  final TextEditingController lastnameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxBool obscureText = true.obs;

  final String baseUrl = "http://172.20.10.2:8000/api";
  final AuthService auth = Get.find<AuthService>();

  void toggleObscureText() {
    obscureText.value = !obscureText.value;
  }

  Future<void> register() async {
    if (firstnameController.text.isEmpty ||
        lastnameController.text.isEmpty ||
        emailController.text.isEmpty ||
        passwordController.text.isEmpty) {
      Get.snackbar('Error', 'Please fill in all fields');
      return;
    }

    isLoading.value = true;

    try {
      final api = Api();

      final response = await api.post(
        url: "$baseUrl/user/register",
        body: {
          'name': firstnameController.text,
          'last_name': lastnameController.text,
          'email': emailController.text,
          'password': passwordController.text,
        },
        token: null, 
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['created'] == true && data['token'] != null) {
          String token = data['token'];
          await auth.saveToken(token); 

          Get.snackbar('Success', 'Please check your email for verification code');

          Get.toNamed('/verify', arguments: {
            'email': emailController.text,
          });
        } else {
          Get.snackbar('Error', 'Registration failed');
        }
      } else if (response.statusCode == 422) {
        final data = jsonDecode(response.body);
        Get.snackbar('Validation Error', data.toString());
      } else {
        Get.snackbar('Error', 'Server error: ${response.statusCode}');
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
