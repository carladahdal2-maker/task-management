import 'package:get/get.dart';
import 'package:task_app/controller/navigationController.dart';
import 'package:task_app/controller/teamscontroller.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(NavigationController()); // هذا أساسي للتنقل
    Get.lazyPut<TeamController>(() => TeamController()); // يتم تحميله عند أول طلب
  }
}