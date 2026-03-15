import 'dart:async';
import 'package:get/get.dart';
import 'package:task_app/screens/onboarding.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    Future.delayed(const Duration(seconds: 2), () {
      Get.off(const Onboarding());
    });
  }
}