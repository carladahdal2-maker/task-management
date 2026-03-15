import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:task_app/helper/Api.dart';

class VerifyCodeController extends GetxController {
  final TextEditingController codeController = TextEditingController();
  final RxBool isLoading = false.obs;
  String baseUrl = "http://172.20.10.2:8000/api";

  Future<void> verifyCode(String email) async {
    if (codeController.text.isEmpty) {
      Get.snackbar('Error', 'Please enter verification code');
      return;
    }

    isLoading.value = true;

  try {
      var api = Api();
      var response = await api.post(
        url: "$baseUrl/user/verify",
        body: {'code': codeController.text},
        token: null,
        useJson: false, 
      );
      final responseBody = response.body.trim();
      String message;

      try {
        final data = responseBody.startsWith("{")
            ? Map<String, dynamic>.from(await jsonDecode(responseBody))
            : null;
        message = data?['message'] ?? responseBody;
      } catch (_) {
        message = responseBody.replaceAll('"', '');
      }

      if (message.toLowerCase().contains('success')) {
        Get.snackbar('Success', message);
        Get.offAllNamed('/home');
      } else {
        Get.snackbar('Error', message);
      }

    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
