import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:task_app/controller/teamscontroller.dart';
class CreateTeamPage extends StatefulWidget {
  @override
  State<CreateTeamPage> createState() => _CreateTeamPageState();
}

class _CreateTeamPageState extends State<CreateTeamPage> {
  final TeamController controller = Get.find();
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _usersController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text("Create Team",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold),),
        backgroundColor: Colors.blue[900],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: ListView(
          children: [
            SizedBox(height: 16),
            _buildInputField("Team name", _nameController),
            SizedBox(height: 12),
            _buildInputField("Team description", _descController),
            SizedBox(height: 12),
            _buildInputField("Usernames (comma separated)", _usersController,
                hint: "e.g: yara,lama,yousef"),
            SizedBox(height: 40),
            ElevatedButton.icon(
              icon: Icon(Icons.add,color:  Colors.white,),
              label: Text("Create Team",style: TextStyle(color: Colors.white),),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[900],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () {
                final userNames = _usersController.text
                    .split(',')
                    .map((e) => e.trim())
                    .where((e) => e.isNotEmpty)
                    .toList();

                controller.createTeam(
                  name: _nameController.text.trim(),
                  description: _descController.text.trim(),
                  userNames: userNames,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller,
      {String? hint}) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
    );
  }
}
