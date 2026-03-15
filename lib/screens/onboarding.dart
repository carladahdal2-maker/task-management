import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:task_app/view/boarding_widget.dart';

class Onboarding extends StatelessWidget {
  const Onboarding({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: <Widget>[
          const BoardingWidget(
            imagePath: 'assets/images/onboarding.jpg',
            titleText: 'Welcome To Our App',
            subtitleText:
                'Easily add, edit, and categorize your tasks with custom lists. ',
            nextRoute: '/join',
            buttontext: 'Lets get started !',
          ),
          Positioned(
            top: 20,
            right: 4,
            child: TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Colors.black87,
                padding: const EdgeInsets.symmetric(
                    horizontal: 30.0, vertical: 15.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              onPressed: () {
                Get.offNamed('/join');
              },
              child: const Text('Skip'),
            ),
          )
        ],
      ),
    );
  }
}