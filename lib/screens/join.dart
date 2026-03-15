import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Join extends StatelessWidget {
  const Join({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/join.jpg',
                fit: BoxFit.cover,
              ),
            ),
            Center(
              child: Column(
               // mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: 270,),
                  const SizedBox(
                    width: 250.0,
                    child: DefaultTextStyle(
                        style: TextStyle(
                          fontSize: 50.0,
                          letterSpacing: 1,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Agne',
                          color: Colors.black,
                        ),
                        child: Text(
                            'Explore the app and start managing your tasks.')),
                  ),
                  const SizedBox(height: 80.0),
                  ElevatedButton(
                    onPressed: () {
                      Get.toNamed('/signin');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0041C2),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 130.0,
                        vertical: 16.0,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                    ),
                    child: const Text(
                      'Sign in',
                      style: TextStyle(fontSize: 24.0),
                    ),
                  ),
                  const SizedBox(height: 20.0),
                  ElevatedButton(
                    onPressed: () {
                      Get.toNamed('/signup');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0041C2),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 130.0,
                        vertical: 16.0,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                    ),
                    child: const Text(
                      'Sign up',
                      style: TextStyle(fontSize: 24),
                    ),
                  ),
                  const SizedBox(height: 20.0),
                  RichText(
                    text: TextSpan(
                      children: <TextSpan>[
                        const TextSpan(
                            text: 'Do not have an account?',
                            style: TextStyle(color: Colors.black)),
                        TextSpan(
                            text: ' guest',
                            style: TextStyle(color: Colors.blue[900]),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                Get.offNamed('/home');
                              }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20)
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}