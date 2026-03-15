import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:task_app/controller/teamscontroller.dart';
import 'package:task_app/screens/singleteamPage.dart';

class TeamsPage extends StatefulWidget {
  @override
  _TeamsPageState createState() => _TeamsPageState();
}

class _TeamsPageState extends State<TeamsPage> {
  final TeamController controller = Get.put(TeamController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100], 
      appBar: AppBar(
        title: Text("Teams",style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold),),
        backgroundColor: Colors.blue[900],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        if (controller.teams.isEmpty) {
          return Center(
            child: Text(
              "Create a team and enjoy our app",
              style: TextStyle(fontSize: 16, color: Colors.grey[700]),
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(12),
          itemCount: controller.teams.length,
          itemBuilder: (_, index) {
            final team = controller.teams[index];
            return GestureDetector(
              onTap: () async {
       final result=   await Get.to(() => SingleTeamPage(
  teamName: team.name,
  teamId: team.id,
  teamDesc: team.description,
));
if (result == true) {
  await controller.fetchTeams(); // فقط إذا صار تعديل
}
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
                        child: Icon(Icons.group, color: Colors.white),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              team.name,
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87),
                            ),
                            SizedBox(height: 4),
                            Text(
                              team.description ,
                              style: TextStyle(
                                  fontSize: 14, color: Colors.grey[700]),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.arrow_forward_ios,
                          size: 16, color: Colors.grey[600]),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      }),
           floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed('/create-team'),
        backgroundColor: Colors.blue[900],
        icon: Icon(Icons.add,color:  Colors.white,),
        label: Text(
          "Create Team",
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}
