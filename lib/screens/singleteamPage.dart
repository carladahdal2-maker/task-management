import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:task_app/controller/project_controller.dart';
import 'package:task_app/controller/Team_detailesController.dart';
import 'package:task_app/screens/EditTeamPage.dart';
import 'package:task_app/screens/team_members.dart';
import 'package:task_app/widjets/project_list.dart';

class SingleTeamPage extends StatelessWidget {
  final String teamName;
  final int teamId;
  final String teamDesc;

  const SingleTeamPage({
    super.key,
    required this.teamName,
    required this.teamId,
    required this.teamDesc,
  });

  @override
  Widget build(BuildContext context) {
    final teamController = Get.put(
      SingleTeamController(
        teamId: teamId,
        name: teamName,
        description: teamDesc,
      ),
    );

    final projectController = Get.put(
      ProjectController(teamId: teamId),
    );

    projectController.fetchTeamProjects();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Obx(() => Text(teamController.teamName.value, style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold))),
        backgroundColor: Colors.blue[900],
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: Colors.white),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'members',
                child: Row(children: [Icon(Icons.group,color: Colors.blue[900],), SizedBox(width: 8), Text("Members")]),
              ),
              PopupMenuItem(
                value: 'edit',
                child: Row(children: [Icon(Icons.edit,color: Colors.blue[900]), SizedBox(width: 8), Text("Edit Team Info")]),
              ),
              PopupMenuItem(
                value: 'leave',
                child: Row(children: [Icon(Icons.exit_to_app,color: const Color.fromARGB(255, 253, 46, 31)), SizedBox(width: 8), Text("Leave Team")]),
              ),
            ],
            onSelected: (value) async {
              if (value == 'members') {
                Get.to(() => TeamMembersPage(controller: teamController));
              } else if (value == 'leave') {
       await Get.dialog(
  Dialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
    child: ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: 400, // ⬅️ هيك منقلل عرض الديالوج
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Leave Team',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0D47A1),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Do you really want to leave this team?',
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
                    Get.back();
                    teamController.leaveTeam();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Leave', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  ),
);
              } else if (value == 'edit') {
  final result = await Get.to(() => EditTeamPage());

  if (result == true) {
    print("Team info updated.");
  }
}},),
        ],
      ),
      body: ProjectListWidget(projectController: projectController),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final TextEditingController projectNameController = TextEditingController();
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
              'New Project',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0D47A1),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: projectNameController,
              decoration: InputDecoration(
                hintText: "Enter project name",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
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
                  onPressed: () async {
                    final name = projectNameController.text.trim();
                    if (name.isNotEmpty) {
                      Get.back();
                      await projectController.createProject(name);
                      await projectController.fetchTeamProjects();
                    } else {
                      Get.snackbar("Validation", "Project name is required");
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF0D47A1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Create', style: TextStyle(color: Colors.white)),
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
        icon: Icon(Icons.add,color: Colors.white),
        label: Text("New Project",style: TextStyle(color: Colors.white),),
        backgroundColor: Colors.blue[900],
      ),
    );
  }
}
