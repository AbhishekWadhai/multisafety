import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:multisafety/app_constants/app_strings.dart';
import 'package:multisafety/routes/routes_string.dart';
import 'package:multisafety/services/api_services.dart';
import 'package:multisafety/services/check_for_update.dart';
import 'package:multisafety/services/jwt_service.dart';
import 'package:multisafety/services/shared_preferences.dart';

class LoginController extends GetxController {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  String fcmToken = Strings.fcmToken;
  RxBool rememberMe = false.obs;
  var isLoading = false.obs;
  var isPasswordHidden = true.obs;
  String version = "";

  onInit() async {
    super.onInit();
    await getUserCredentials();
    version = await CheckForUpdate().getCleanVersion();
  }

  getUserCredentials() async {
    var username = await SharedPrefService().getString("userEmail");
    var password = await SharedPrefService().getString("userPassword");
    var remembered = await SharedPrefService().getBool("saveEnabled");
    if (remembered ?? false) {
      rememberMe.value = remembered ?? false;
      usernameController.text = username ?? "";
      passwordController.text = password ?? "";
    }
  }

  saveUserCredentials() async {
    await SharedPrefService().saveString("userEmail", usernameController.text);
    await SharedPrefService().saveString(
      "userPassword",
      passwordController.text,
    );

    await SharedPrefService().saveBool("saveEnabled", rememberMe.value);
  }

  String? validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      return 'Username is required';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    return null;
  }

  void handleLogin() async {
    if (formKey.currentState?.validate() ?? false) {
      isLoading.value = true;

      // If the form is valid, display a snackbar and navigate
      try {
        final a = await ApiService().postRequest("user/login", {
          "emailId": usernameController.text,
          "password": passwordController.text,
          "appVersion": "1.0.2",
          "fcmToken": fcmToken,
        });
        // print(a);
        if (a != null) {
          print(a['downloadLink']);
          if (a['downloadLink'] != null) {
            Get.snackbar(
              "Login Failed",
              "Update your Application to Continue",
              backgroundColor: Colors.red,
              colorText: Colors.white,
            );
            CheckForUpdate().showUpdateDialog(a["downloadLink"]);
          } else {
            if (rememberMe.value) {
              await saveUserCredentials();
            }

            await SharedPrefService().saveString("token", a["token"]);
            await SharedPrefService().saveString(
              "userDetails",
              jsonEncode(a["user"]),
            );
            await isTokenValid();
            Get.offAllNamed(Routes.homePage);
          }
        } else {
          Get.snackbar(
            "Login Failed",
            "Enter valid credentials",
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
        }
      } catch (e) {
        Get.snackbar(
          "Login Failed",
          "Enter valid credentials, Or Check your Internet Connection",
          duration: Duration(seconds: 10),
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        print(e);
      } finally {}
      isLoading.value = false;
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
