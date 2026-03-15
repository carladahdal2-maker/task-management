// lib/screens/edit_profile_page.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:task_app/controller/settingsController.dart';

class EditProfilePage extends StatelessWidget {
  EditProfilePage({super.key});

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  static const Color blue900 = Color(0xFF0D47A1);

  @override
  Widget build(BuildContext context) {
    final c = Get.find<SettingsController>();
    _nameController.text = c.name.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: blue900,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Name'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                validator: (value) =>
                    value == null || value.isEmpty ? 'Enter your name' : null,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Enter your name',
                ),
              ),
              const SizedBox(height: 24),
              Obx(
                () => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: c.isLoading.value
                        ? null
                        : () {
                            if (_formKey.currentState!.validate()) {
                              c.updateProfile(
                                newName: _nameController.text.trim(),
                              );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: blue900,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: c.isLoading.value
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Save Changes',style: TextStyle(fontSize: 18),),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
