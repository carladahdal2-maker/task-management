import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:task_app/binding/app_binding.dart';
import 'package:task_app/screens/completedtasks.dart';
import 'package:task_app/screens/createteam.dart';
import 'package:task_app/screens/editprofpage.dart';
import 'package:task_app/screens/home.dart';
import 'package:task_app/screens/join.dart';
import 'package:task_app/screens/language.dart';
import 'package:task_app/screens/login.dart';
import 'package:task_app/screens/notifications.dart';
import 'package:task_app/screens/onboarding.dart';
import 'package:task_app/screens/register.dart';
import 'package:task_app/screens/splash_screen.dart';
import 'package:task_app/screens/Homeview.dart';
import 'package:task_app/screens/teamsPage.dart';
import 'package:task_app/screens/verifyPage.dart';
import 'package:task_app/services/AuthService.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init(); 
  final auth = await Get.putAsync<AuthService>(() async => AuthService().init());
  final startRoute = (auth.token.value == null || auth.token.value!.isEmpty)
      ? "/signin"
      : "/home";
ever(auth.token, (value) {
  if (value == null || value.isEmpty) {
    if (Get.isSnackbarOpen) {
      Get.closeAllSnackbars();
    }
    Get.offAllNamed("/signin");
  }
});

  runApp(MyApp(initialRoute: startRoute));
}

class MyApp extends StatelessWidget {
  final String initialRoute;
  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Task Manager App',
      debugShowCheckedModeBanner: false,
      initialBinding: AppBinding(), 
      theme: ThemeData(
        primarySwatch: Colors.indigo,
      ),
initialRoute: initialRoute ,
      getPages: [
        GetPage(name: '/language', page: () => Language()),
        GetPage(name: '/homeview', page: () => HomeView()),
        GetPage(name: '/notifications', page: () => Notifications()),
        GetPage(name: '/completedTasks', page: () => Completedtasks()),
         GetPage(name: "/editProfile", page: () => EditProfilePage()),
        GetPage(name: '/verify', page: () => VerifyCodePage()),
        GetPage(name: '/create-team', page: () => CreateTeamPage()),
         GetPage(name: '/splash', page: () => Splash()),
        GetPage(name: '/home', page: () => Home()),
        GetPage(name: '/teams', page: () => TeamsPage()),
         GetPage(name: "/boarding", page: () => const Onboarding()),
        GetPage(name: "/join", page: () => const Join()),
        GetPage(name: "/signin", page: () => Login()),
        GetPage(name: "/signup", page: () => Register()),   
      ],
    );
  }
}