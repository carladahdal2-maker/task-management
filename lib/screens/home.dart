import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:task_app/controller/navigationController.dart';
import 'package:task_app/screens/settingsPage.dart';
import 'package:task_app/screens/Homeview.dart';
import 'package:task_app/screens/teamsPage.dart';
class Home extends StatelessWidget {
  final NavigationController navController = Get.find();
  final List<Widget> pages = [
    HomeView(),   
    TeamsPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
          body: pages[navController.selectedIndex.value],
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: navController.selectedIndex.value,
            onTap: navController.changePage,
            selectedItemColor: Colors.indigo,
            unselectedItemColor: Colors.grey,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.task_alt_outlined),
                label: 'Tasks',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.group_outlined),
                label: 'Teams',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.settings_outlined),
                label: 'Settings',
              ),
            ],
          ),
        ));
  }
}
