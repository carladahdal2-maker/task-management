import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:task_app/controller/task_detailsController.dart';
import 'package:task_app/model/taskModel.dart';

class TaskDetailsPage extends StatelessWidget {
  
  final TaskModel task;
  const TaskDetailsPage({super.key, required this.task});
  @override
  Widget build(BuildContext context) {
    final TaskDetailsController controller = Get.put(TaskDetailsController());
    final TextEditingController commentController = TextEditingController();

  if (controller.task.value == null || controller.task.value!.id != task.id) {
    controller.loadTask(task);
    
  }
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Task Details",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue[800],
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white),
            tooltip: "Edit Task",
            onPressed: () {
              showUpdateTaskDialog(context, controller);
            },
          ),
         IconButton(
          icon: const Icon(Icons.delete, color: Colors.white),
          tooltip: "Delete Task",
          onPressed: () {
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text("Delete Task"),
                content: const Text("Are you sure you want to delete this task?"),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: () async {
                      Navigator.pop(context);
                      await controller.deleteTask(task.id);
                    },
                    child: const Text("Delete", style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),);  
              }),
              IconButton(
  icon: const Icon(Icons.person_add, color: Colors.white),
  tooltip: "Assign User",
  onPressed: () {
    showDialog(
      context: context,
      builder: (_) => _assignUserDialog(context, controller, task.id),
    );
  },
),

  ],
),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final t = controller.task.value;
        if (t == null) {
          return const Center(child: Text("Task not found"));
        }
        
        return Padding(
          padding: const EdgeInsets.all(16),
          child: ListView(
            children: [
              _detailRow("Title", t.content),
              _detailRow("ID", t.id.toString()),
              _detailRow("Assigned To", controller.assignedName),
              _detailRow("Status", t.status),
         //     _detailRow("created at",
         //         t.createdAt != null ? DateFormat.yMMMd().format(t.createdAt!) : "Not set"),
              _detailRow("Priority", t.priority),
              _detailRow("Deadline",
                  t.dueDate != null ? DateFormat.yMMMd().format(t.dueDate!) : "No deadline"),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 10),
 SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.play_arrow, color: Colors.white),
                  label: const Text(
                    "Start Task",
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                  onPressed: () {
                    controller.startTaskTeam(task.id);
                  },
                ),
              ),
               const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 10),
               SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.check, color: Colors.white),
                  label: const Text(
                    "Finish Task",
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  onPressed: () {
                    controller.finishTask(task.id);
                  },
                ),
              ),
               const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 10),
SizedBox(
  width: double.infinity,
  child: ElevatedButton.icon(
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.orange,
      padding: const EdgeInsets.symmetric(vertical: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    icon: const Icon(Icons.link, color: Colors.white),
    label: const Text(
      "Add Dependency",
      style: TextStyle(
          fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
    ),
    onPressed: () {
      showDialog(
        context: context,
        builder: (_) => _dependencyDialog(context, controller, task.id),
      );
    },
  ),
),
    const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 10),
              // Add Comment Section
              const Text(
                "Add Comment",
                style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: commentController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: "Write your comment...",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                icon: const Icon(Icons.send, color: Colors.white),
                label: const Text("Submit Comment",
                    style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[800],
                  shape:
                      RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () async {
                  final text = commentController.text.trim();
                  if (text.isNotEmpty) {
                    await controller.addComment(text);
                    commentController.clear();
                    await controller.loadComments(); // refresh comments
                  } else {
                    Get.snackbar("Error", "Comment cannot be empty");
                  }
                },
              ),

              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 10),

              // Comments Section
              const Text(
                "Comments",
                style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blue),
              ),
              const SizedBox(height: 10),
              Obx(() {
                if (controller.comments.isEmpty) {
                  return const Text("No comments yet");
                }
                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.comments.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, index) {
                    final comment = controller.comments[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(comment.userName,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(comment.content),
                      trailing: Text(comment.createdAt,
                          style:
                              const TextStyle(fontSize: 12, color: Colors.grey)),
                    );
                  },
                );
              }),
            ],
          ),
        );
      }),
    );
  }

  // Compact detail row instead of card
  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
              width: 100,
              child: Text(
                "$label:",
                style:
                    const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
              )),
          Expanded(
              child: Text(
            value,
            style: const TextStyle(fontSize: 15),
          )),
        ],
      ),
    );
  }
void showUpdateTaskDialog(BuildContext context, TaskDetailsController controller) {
  final contentController =
      TextEditingController(text: controller.task.value?.content ?? "");
final dueDateController = TextEditingController(
  text: controller.task.value?.dueDate != null
      ? DateFormat('dd/MM/yyyy').format(controller.task.value!.dueDate!)
      : "",
);


  String? selectedPriority = controller.task.value?.priority;
  String? selectedStatus = controller.task.value?.status;

  final themeColor = Colors.blue[900]!;

  showDialog(
    context: context,
    builder: (_) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 6,
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Update Task",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: themeColor),
              ),
              const SizedBox(height: 16),

              // Content
              TextField(
                controller: contentController,
                decoration: InputDecoration(
                  labelText: "Content",
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: themeColor, width: 2),
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 16),

              // Due Date
              _dateField(context, "Due Date", dueDateController, controller.task.value?.dueDate, themeColor),
              const SizedBox(height: 16),

              // Priority
              DropdownButtonFormField<String>(
                value: selectedPriority,
                items: ["low", "medium", "high"]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                decoration: InputDecoration(
                  labelText: "Priority",
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: themeColor, width: 2),
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onChanged: (v) => selectedPriority = v,
              ),
              const SizedBox(height: 16),

              // Status dropdown
              DropdownButtonFormField<String>(
                value: selectedStatus,
                items: ["todo", "in_progress", "finish", "overdue"]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                decoration: InputDecoration(
                  labelText: "Status",
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: themeColor, width: 2),
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onChanged: (v) => selectedStatus = v,
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[50],
                      foregroundColor: themeColor,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text("Cancel", style: TextStyle(color: themeColor, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: themeColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                   onPressed: () {
  Navigator.pop(context);
  controller.updateTask(
    content: contentController.text,
    dueDate: dueDateController.text, 
    priority: selectedPriority,
    status: selectedStatus,
  );
},

                    child: const Text("Save", style: TextStyle(fontWeight: FontWeight.bold)),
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

Widget _dateField(BuildContext context, String label,
    TextEditingController controller, DateTime? initialDate, Color themeColor) {
  return TextField(
    controller: controller,
    readOnly: true,
    decoration: InputDecoration(
      labelText: label,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: themeColor, width: 2),
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    ),
    onTap: () async {
      DateTime? picked = await showDatePicker(
        context: context,
        initialDate: initialDate ?? DateTime.now(),
        firstDate: DateTime(2000),
        lastDate: DateTime(2100),
      );
      if (picked != null) {
        // بس للعرض
        controller.text = DateFormat('dd/MM/yyyy').format(picked);
        // خزّن القيمة الحقيقية بالتاسك نفسه
        controller.selection = TextSelection.fromPosition(
          TextPosition(offset: controller.text.length),
        );
      }
    },
  );
}

Widget _dependencyDialog(BuildContext context, TaskDetailsController controller, int taskId) {
  final depIdController = TextEditingController();
  String selectedType = "ss";

  return AlertDialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    title:  Text(
      "Add Dependency",
      style: TextStyle(
        color: Colors.blue[900], 
        fontWeight: FontWeight.bold,
      ),
    ),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: depIdController,
          decoration: InputDecoration(
            labelText: "Dependency Task ID",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: selectedType,
          decoration: InputDecoration(
            labelText: "Dependency Type",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          items: const [
            DropdownMenuItem(value: "ss", child: Text("Start → Start (SS)")),
            DropdownMenuItem(value: "sf", child: Text("Start → Finish (SF)")),
            DropdownMenuItem(value: "fs", child: Text("Finish → Start (FS)")),
            DropdownMenuItem(value: "ff", child: Text("Finish → Finish (FF)")),
          ],
          onChanged: (value) {
            if (value != null) selectedType = value;
          },
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child:  Text("Cancel",style: TextStyle(color: Colors.blue[900],),),
      ),
      ElevatedButton(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: () async {
          final depId = int.tryParse(depIdController.text.trim());
          if (depId == null) {
            Get.snackbar("Error", "Please enter a valid dependency task ID");
            return;
          }
          Navigator.pop(context);
          await controller.addDependency(
            taskId: taskId,
            dependencyId: depId,
            type: selectedType,
          );
        },
        child:  Text("Add",style: TextStyle(color: Colors.blue[900],),),
      ),
    ],
  );
}

Widget _assignUserDialog(BuildContext context, TaskDetailsController controller, int taskId) {
  final userController = TextEditingController();

  return AlertDialog(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    title:  Text(
      "Assign User",
      style: TextStyle(
        color: Colors.blue[900], // blue[900]
        fontWeight: FontWeight.bold,
      ),
    ),
    content: TextField(
      controller: userController,
      decoration: InputDecoration(
        labelText: "Enter username",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child:  Text("Cancel",style: TextStyle(color: Colors.blue[900],),),
      ),
      ElevatedButton(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: () async {
          final username = userController.text.trim();
          if (username.isEmpty) {
            Get.snackbar("Error", "Please enter a username");
            return;
          }
          Navigator.pop(context);
          await controller.assignUser(taskId, username);
        },
        child:  Text("Assign",style: TextStyle(color: Colors.blue[900],),),
      ),
    ],
  );
}}