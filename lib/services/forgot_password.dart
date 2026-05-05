import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:multisafety/services/api_services.dart';
import 'package:multisafety/widgets/custom_textfield.dart';
import 'package:multisafety/widgets/helper_widgets/success_animation_indicator.dart';

class ForgotPasswordController extends GetxController {
  var email = ''.obs;
  var otp = ''.obs;
  var newPassword = ''.obs;
  var isOtpSent = false.obs;
  var isLoading = false.obs;
  var isSentEmailValid = true.obs;
  var isResetSuccessful = false.obs;

  final emailController = TextEditingController();
  final otpController = TextEditingController();
  final passwordController = TextEditingController();

  void sendOtp() async {
    isLoading.value = true;
    if (emailController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter your email',
        backgroundColor: Colors.yellow,
        colorText: Colors.white,
      );
      isLoading.value = false;
      return;
    } else {
      try {
        var response = await ApiService().postRequest("user/forgot-password", {
          "emailId": emailController.text,
        });
        print(response);
        if (response["success"]) {
          isOtpSent.value = true;
        } else if (response["message"] ==
            "OTP already sent. Please wait before requesting again.") {
          isOtpSent.value = true;
        } else {
          isSentEmailValid.value = false;
          Get.snackbar(
            'Failed',
            response["message"],
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }

        isLoading.value = false;
      } catch (e) {
        isLoading.value = false;
        Get.snackbar(
          'Error',
          'Unable to send OTP',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
  }

  void resetPassword() async {
    if (otpController.text.isEmpty || passwordController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter OTP and new password',
        backgroundColor: Colors.yellow,
        colorText: Colors.white,
      );
      return;
    } else {
      Map<String, String> data = {
        "emailId": emailController.text,
        "otp": otpController.text,
        "newPassword": passwordController.text,
      };
      try {
        isLoading.value = true;

        await ApiService().postRequest("user/reset-password", data);
        print(jsonEncode(data));
        isLoading.value = false;
        isResetSuccessful.value = true;
        Get.snackbar(
          'Success',
          'Password has been reset',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } catch (e) {
        print(jsonEncode(data));
        print("_________________$e");
        isLoading.value = false;
        Get.snackbar(
          'Error',
          'Unable to Change Password',
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }

    // TODO: Replace this with actual API call
  }
}

class ForgotPasswordDialog extends StatelessWidget {
  final ForgotPasswordController controller = Get.put(
    ForgotPasswordController(),
  );
  String title;
  ForgotPasswordDialog({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Container(
        padding: EdgeInsets.all(20),
        child: controller.isLoading.value
            ? SizedBox(
                height: 100,
                child: Center(child: CircularProgressIndicator()),
              )
            : controller.isResetSuccessful.value
            ? SuccessAnimationIndicator(
                messageText: "Password changed successfully",
                buttonAction: () => navigator?.pop(),
              )
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        Spacer(),
                        IconButton(
                          onPressed: () async {
                            final shouldClose = await showCloseConfirmation(
                              context,
                            );

                            if (!context.mounted) return; // ✅ guard

                            if (shouldClose) {
                              Navigator.of(context).pop();
                            }
                          },
                          icon: CircleAvatar(
                            backgroundColor: Colors.grey.shade400,
                            foregroundColor: Colors.white,
                            radius: 15,
                            child: Icon(Icons.close),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    if (!controller.isOtpSent.value) ...[
                      CustomTextField(
                        fieldName: "Email",
                        labelText: "Enter email",
                        controller: controller.emailController,
                      ),
                      SizedBox(height: 16),
                      controller.isSentEmailValid.value
                          ? SizedBox.shrink()
                          : Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                "No user found with this email",
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                      SizedBox(height: 16),
                      Text(
                        "OTP to reset password will be sent on the email provided by you",
                        style: TextStyle(fontSize: 12),
                      ),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: controller.sendOtp,
                        child: Text("Generate OTP"),
                      ),
                    ] else ...[
                      CustomTextField(
                        fieldName: 'OTP',
                        controller: controller.otpController,
                        labelText: 'Enter OTP',
                        keyboardType: TextInputType.number,
                      ),
                      SizedBox(height: 16),
                      CustomTextField(
                        fieldName: 'New Password',
                        controller: controller.passwordController,
                        labelText: 'Enter New Password',
                        isPassword: true,
                      ),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: controller.resetPassword,
                        child: Text("Reset Password"),
                      ),
                      SizedBox(height: 16),
                      Text(
                        "OTP to reset password is sent on your email",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}

Future<bool> showCloseConfirmation(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20), // adjust radius here
      ),
      title: Text("Want to close it?"),
      content: Text("Will loose all the progress you made?"),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text("No"),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text("Yes"),
        ),
      ],
    ),
  );

  return result ?? false;
}
