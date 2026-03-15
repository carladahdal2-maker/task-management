import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:task_app/controller/settingsController.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const Color blue900 = Color(0xFF0D47A1);

  @override
  Widget build(BuildContext context) {
    final c = Get.put(SettingsController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.w600,
        ),
        backgroundColor: blue900,
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.white,
      body: Obx(() => c.isLoading.value 
  ? Center(child: CircularProgressIndicator()) 
  :ListView(
          children: [
            const SizedBox(height: 20),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircleAvatar(
                  radius: 40,
                  backgroundColor: blue900,
                  child: Icon(Icons.person, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 10),
                Text(
                  c.name.value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  c.email.value,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    Get.toNamed("/editProfile");
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: blue900,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Edit profile info'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(height: 0),

            ListTile(
              leading: const Icon(Icons.language, color: blue900),
              title: const Text('Language'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Get.toNamed("/language"),
            ),
            const Divider(height: 0),

            ListTile(
              leading: const Icon(Icons.check_circle_outline,color: Colors.green,),
              title: const Text('Completed Tasks'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Get.toNamed("/completedTasks"),
            ),
            const Divider(height: 0),

            ListTile(
              leading: const Icon(Icons.notifications, color: blue900),
              title: const Text('Notifications'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Get.toNamed("/notifications"),
            ),
            const Divider(height: 0),

            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
               await Get.dialog(
  Dialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Confirm Logout',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0D47A1),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Are you sure you want to log out?',
              style: TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Get.back(),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Color(0xFF0D47A1)),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    c.logout(); // استدعاء تسجيل الخروج
                    Get.back();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0D47A1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Logout',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  ),
);
              },
            ),
          ],
        ),
      ),
    );
  }
}
