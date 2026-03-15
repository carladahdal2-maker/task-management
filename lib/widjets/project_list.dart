import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:task_app/controller/project_controller.dart';
import 'package:task_app/screens/project_detailspage.dart';

class ProjectListWidget extends StatelessWidget {
  final ProjectController projectController;
  const ProjectListWidget({super.key, required this.projectController});
  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (projectController.isProjectsLoading.value) {
        return Center(child: CircularProgressIndicator());
      }
      if (projectController.teamProjects.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.only(top: 100),
            child: Text(
              "No projects yet.\nClick + to create one.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.black54),
            ),
          ),
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: projectController.teamProjects.length,
        itemBuilder: (context, index) {
          final project = projectController.teamProjects[index];

           return GestureDetector(
  onTap: () {
    Get.to(() => ProjectDetailsPage(
      project: project,
      projectController: projectController,
    ));
  },
  child: Card(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
    elevation: 4,
    margin: EdgeInsets.only(bottom: 12),
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.blue[800],
            child: Icon(Icons.work_outline, color: Colors.white),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  project["name"] ?? "Unnamed Project",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 4),
                
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[600]),
        ],
      ),
    ),
  ),
);
        },
      );
    });
  }
}
