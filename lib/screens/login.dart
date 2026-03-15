import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:task_app/controller/login_controller.dart';
import 'package:task_app/screens/forgot_password.dart';

class Login extends StatelessWidget {
  final LoginController _loginController = Get.put(LoginController());
  Login({super.key});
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
                children: [
                  const SizedBox(height: 130),
                  Image.asset(
                    'assets/images/logo1.png',
                    //color: Colors.black,
                    width: 100,
                    height: 100,
                  ),
                  const SizedBox(height: 30),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 40.0),
                    child: Column(
                      children: [
                        TextField(
                          controller: _loginController.emailController,
                          style: const TextStyle(color: Colors.black),
                          decoration: InputDecoration(
                            hintText: 'Email',
                            hintStyle: const TextStyle(color: Colors.black38),
                            prefixIcon:
                                Icon(Icons.email, color: Colors.blue[900]),
                            filled: true,
                            fillColor: Colors.transparent,
                            enabledBorder: OutlineInputBorder(
                              borderSide: const BorderSide(color: Colors.black),
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: const BorderSide(color: Colors.black),
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Obx(() => TextField(
                              controller: _loginController.passwordController,
                              obscureText: _loginController.obscureText.value,
                              style: const TextStyle(color: Colors.black),
                              decoration: InputDecoration(
                                hintText: 'Password',
                                hintStyle:
                                    const TextStyle(color: Colors.black38),
                                prefixIcon:
                                    Icon(Icons.lock, color: Colors.blue[900]),
                                filled: true,
                                fillColor: Colors.transparent,
                                enabledBorder: OutlineInputBorder(
                                  borderSide:
                                      const BorderSide(color: Colors.black),
                                  borderRadius: BorderRadius.circular(12.0),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide:
                                      const BorderSide(color: Colors.black),
                                  borderRadius: BorderRadius.circular(12.0),
                                ),
                              ),
                            )),
                        // Forgot password widget
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {Get.to(() => ForgotPasswordPage());
                            },
                            child: Text(
                              'Forgot Password?',
                              style: TextStyle(
                                color: Colors.blue[900],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
              SizedBox(
  width: double.infinity,
  child: ElevatedButton(
    onPressed: () async {
      print("Sign In Button Pressed"); // debug
      await _loginController.signIn();
    },
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFF0041C2),
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
    ),
    child: const Text(
      'Sign In',
      style: TextStyle(fontSize: 20.0),
    ),
  ),
),
SizedBox(height: 10,),
                     Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Don't have an account? "),
                GestureDetector(
                  onTap: () {
                    Get.toNamed("/signup"); // يروح عصفحة التسجيل
                  },
                  child: Text(
                    "Signup",
                    style: TextStyle(
                      color: Colors.blue[800],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
              ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}