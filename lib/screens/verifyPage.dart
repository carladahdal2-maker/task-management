import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:task_app/controller/verifyController.dart';

class VerifyCodePage extends StatelessWidget {
  final VerifyCodeController _verifyController = Get.put(VerifyCodeController());

  @override
  Widget build(BuildContext context) {
    final email = Get.arguments['email'];

    return Scaffold(
      appBar: AppBar(
        title: Text('Verify Email'),
        backgroundColor: Colors.blue[900],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text('Enter the verification code sent to $email'),
            SizedBox(height: 20),
            TextField(
              controller: _verifyController.codeController,
              decoration: InputDecoration(
                hintText: 'Verification Code',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20),
            Obx(() => ElevatedButton(
              onPressed: _verifyController.isLoading.value
                  ? null
                  : () => _verifyController.verifyCode(email),
              child: _verifyController.isLoading.value
                  ? CircularProgressIndicator(color: Colors.white)
                  : Text('Verify'),
            )),
          ],
        ),
      ),
    );
  }
}
