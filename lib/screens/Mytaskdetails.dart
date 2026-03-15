import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:task_app/controller/MytaskController.dart';
import 'package:task_app/model/taskModel.dart';

class Mytaskdetails extends StatelessWidget {
  final TaskModel task;
  const Mytaskdetails({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(Mytaskcontroller());
    controller.fetchdetails(task);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Task Details",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blue[800],
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white),
            onPressed: () => showUpdateTaskDialog(context, controller),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.white),
            onPressed: () {
              Get.defaultDialog(
                title: "Delete Task",
                titleStyle: const TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
                middleText: "Are you sure you want to delete this task?",
                middleTextStyle:
                    const TextStyle(fontSize: 16, color: Colors.black87),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                radius: 16,
                cancel: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[900],
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () => Get.back(),
                  child: const Text("Cancel",
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                confirm: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[700],
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    Get.back();
                    controller.deleteTask(controller.taskId.value);
                  },
                  child: const Text("Delete",
                      style: TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ),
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
              _detailRow("Title", controller.content.value),
              _detailRow("ID", controller.taskId.value.toString()),
              _detailRow("User ID", controller.userId.value.toString()),
              _detailRow("Status", controller.status.value),
              _detailRow("Priority", controller.priority.value),
              _detailRow(
                  "Due Date",
                  controller.dueDate.value.isNotEmpty
                      ? controller.dueDate.value
                      : "No deadline"),
             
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
                    controller.startTask(task.id);
                  },
                ),
              ),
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
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                  onPressed: () {
                    controller.finishTask(task.id);
                  },
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
              width: 100,
              child: Text("$label:",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.blue))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 15))),
        ],
      ),
    );
  }

void showUpdateTaskDialog(BuildContext context, Mytaskcontroller controller) {
  final contentController =
      TextEditingController(text: controller.content.value);
  final dueDateController =
      TextEditingController(text: controller.dueDate.value);

  String? selectedPriority =
      controller.priority.value.isNotEmpty ? controller.priority.value : null;
  String? selectedStatus =
      controller.status.value.isNotEmpty ? controller.status.value : null;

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
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: themeColor),
              ),
              const SizedBox(height: 16),

              // ✏️ الحقل الخاص بالـ Content
              TextField(
                controller: contentController,
                decoration: InputDecoration(
                  labelText: "Content",
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: themeColor, width: 2),
                  ),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 16),

              // 📅 الحقل الخاص بالـ Due Date
              _dateField(context, "Due Date", dueDateController, themeColor),
              const SizedBox(height: 16),

              // ⬇️ الأولوية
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
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onChanged: (v) => selectedPriority = v,
              ),
              const SizedBox(height: 16),

              // ⬇️ الحالة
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
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onChanged: (v) => selectedStatus = v,
              ),
              const SizedBox(height: 20),

              // أزرار Cancel / Save
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[50],
                      foregroundColor: themeColor,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text("Cancel",
                        style: TextStyle(
                            color: themeColor, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: themeColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      controller.updateTask(
                        content: contentController.text,
                        dueDate: dueDateController.text, // 🟢 يضل dd/MM/yy
                        priority: selectedPriority,
                        status: selectedStatus,
                      );
                    },
                    child: const Text("Save",
                        style: TextStyle(fontWeight: FontWeight.bold)),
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
      TextEditingController controller, Color themeColor) {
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
        DateTime initialDate;
        try {
          initialDate = DateFormat('dd/MM/yy').parse(controller.text);
        } catch (_) {
          initialDate = DateTime.now();
        }

        DateTime? picked = await showDatePicker(
          context: context,
          initialDate: initialDate,
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (picked != null) {
          controller.text = DateFormat('dd/MM/yy').format(picked);
        }
      },
    );
  }
}

