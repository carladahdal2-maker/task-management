import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:task_app/controller/taskController.dart';
import 'package:task_app/controller/project_controller.dart';
import 'package:task_app/widjets/tasks_list.dart';

class ProjectDetailsPage extends StatelessWidget {
  final Map<String, dynamic> project;
  final ProjectController projectController;
  const ProjectDetailsPage({
    super.key,
    required this.project,
    required this.projectController,
  });
  @override
  Widget build(BuildContext context) {
    final projectName = project["name"] ?? "Unnamed Project";
    final projectId = project["id"];
    final TaskController taskController =
    Get.put(TaskController(projectId: projectId));

            /// Create Task Dialog
Future<void> showCreateTaskDialog(
    BuildContext context, TaskController controller) async {
  final TextEditingController taskTitleController = TextEditingController();
  final TextEditingController assignedToController = TextEditingController();
  final Rx<DateTime?> selectedDate = Rx<DateTime?>(null);

  await Get.dialog(
    Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Add Task',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[900]),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: taskTitleController,
                decoration: InputDecoration(
                  labelText: 'Task Title',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: assignedToController,
                decoration: InputDecoration(
                  labelText: 'Assigned To (user_id, optional)',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 12),
              Obx(() => Text(
                    selectedDate.value == null
                        ? 'No deadline selected'
                        : 'Deadline: ${DateFormat.yMMMd().format(selectedDate.value!)}',
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  )),
              TextButton(
                onPressed: () async {
                  final DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2101),
                  );
                  if (picked != null) {
                    selectedDate.value = picked;
                  }
                },
                child: const Text('Select Deadline'),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: const Icon(Icons.check, color: Colors.white),
                label: const Text('Add Task',
                    style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[800],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () async {
                  // Format deadline
                  String? dueDateStr;
                  if (selectedDate.value != null) {
                    dueDateStr =
                        "${selectedDate.value!.year}-${selectedDate.value!.month.toString().padLeft(2, '0')}-${selectedDate.value!.day.toString().padLeft(2, '0')}";
                  }
                 Get.back();
                  // Call API
                  await controller.createTask(
                    content: taskTitleController.text.trim(),
                    userName: assignedToController.text.trim().isEmpty
                        ? null
                        : assignedToController.text.trim(),
                    dueDate: dueDateStr,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
    /// نافذة تعديل الاسم
    Future<void> showEditDialog() async {
      final TextEditingController nameController =
          TextEditingController(text: projectName);
      final result = await Get.dialog<String>(
        Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Edit Project Name',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0D47A1),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Project Name',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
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
                          onPressed: () =>
                              Get.back(result: nameController.text.trim()),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue[900],
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Save',
                              style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      if (result != null && result.isNotEmpty && result != projectName) {
        await projectController.editProjectName(projectId, result);
      }
    }
    /// نافذة الحذف
    Future<void> showDeleteDialog() async {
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
                    'Delete Project',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0D47A1),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Are you sure you want to delete this project?',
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
                        onPressed: () async {
  Get.back(); 
  await projectController.deleteProject(
    teamId: projectController.teamId.toString(),
    projectId: projectId.toString(),
  );
},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Delete',
                            style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(projectName, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue[900],
        actions: [
          IconButton(
  onPressed: () => showCreateTaskDialog(context, taskController),
  icon: const Icon(Icons.add, color: Colors.white),
  tooltip: "Add Task",
),
          PopupMenuButton<String>(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            icon: const Icon(Icons.more_vert, color: Colors.white, size: 28),
            onSelected: (value) async {
              if (value == 'edit') {
                await showEditDialog();
              } else if (value == 'delete') {
                await showDeleteDialog();
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit, color: Color(0xFF0D47A1)),
                    SizedBox(width: 8),
                    Text('Edit Project Name'),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Delete Project'),
                  ],
                ),
              ),
            ],
          ),         
        ],
      ),
    body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Project ID: $projectId",
                style: const TextStyle(fontSize: 14, color: Colors.grey)),
            const SizedBox(height: 12),
Expanded(
  child: RefreshIndicator(
    onRefresh: () async {
      await taskController.fetchProjectTasks(); // 🔄 يرجع يجلب المهام من الـ API
    },
    child: TasksListWidget(taskController: taskController),
  ),
),
          ],
        ),
      ),
    );
  }
}