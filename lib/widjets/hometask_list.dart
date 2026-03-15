import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:task_app/controller/HomeController.dart';
import 'package:task_app/controller/MytaskController.dart';
import 'package:task_app/controller/Team_detailesController.dart';
import 'package:task_app/controller/taskController.dart';
import 'package:task_app/screens/Mytaskdetails.dart';
import 'package:task_app/screens/task_details_page.dart';
class HomeTasksListWidget extends StatelessWidget {
  final HomeController controller;

  const HomeTasksListWidget({super.key, required this.controller});

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case "high":
        return const Color.fromARGB(255, 253, 17, 0);
      case "medium":
        return const Color.fromARGB(255, 246, 174, 41);
      case "low":
        return const Color.fromARGB(255, 232, 225, 6);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = Colors.blue[900]!;

    return Obx(() {
      if (controller.isLoadingTasks.value) {
        return Center(
          child: CircularProgressIndicator(color: themeColor),
        );
      }

      if (controller.tasks.isEmpty) {
        return Center(
          child: Text(
            "No tasks found",
            style: TextStyle(color: themeColor.withOpacity(0.6), fontSize: 16),
          ),
        );
      }

      return ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: controller.tasks.length,
        itemBuilder: (context, index) {
          final task = controller.tasks[index];
          final priorityColor = _getPriorityColor(task.priority);

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            elevation: 4,
            shadowColor: themeColor.withOpacity(0.2),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 14,
              ),
              title: Text(
                task.content,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: themeColor,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    Text(
                      "Status: ${task.status}",
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: priorityColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          task.priority,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: priorityColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              trailing: Icon(
                Icons.arrow_forward_ios,
                color: themeColor,
                size: 18,
              ),
              onTap: () async {
                if (task.projectId == null) {
                  // Personal task
                  final result = await Get.to(() => Mytaskdetails(task: task));
                  if (result == true) {
                    final myController = Get.find<Mytaskcontroller>();
                    int idx = controller.tasks.indexWhere((e) => e.id == task.id);
                    if (idx != -1) controller.tasks[idx] = myController.task.value!;
                  }
                } else if (task.project != null) {
                  // Project task
                  Get.put(SingleTeamController(
                    teamId: task.project!.id,
                    name: task.project!.name,
                    description: task.project!.description ?? '',
                  ));
Get.put(TaskController(projectId: task.projectId!));
                  await Get.to(() => TaskDetailsPage(task: task));
                }
              },
            ),
          );
        },
      );
    });
  }
}
