import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_navigation/src/snackbar/snackbar.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:get/get_utils/src/get_utils/get_utils.dart';
import 'dashboard_controller.dart';


class ResetPasswordController extends GetxController {
  final emailController = TextEditingController();
  var isLoading = false.obs;

  void resetPassword() async {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      Get.snackbar(
        "Error",
        "Email cannot be empty",
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (!GetUtils.isEmail(email)) {
      Get.snackbar(
        "Invalid Email",
        "Please enter a valid email address",
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isLoading.value = true;

    try {
      /// 🔹 Firebase Calling
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      /// 🔹 OR API call here
      await Future.delayed(const Duration(seconds: 2));

      Get.snackbar(
        "Email Sent",
        "Password reset link has been sent to $email",
        snackPosition: SnackPosition.BOTTOM,
      );
      emailController.clear();
      Get.find<DashboardController>().changeTabIndex(4);

    } catch (e) {
      Get.snackbar(
        "Error",
        "Something went wrong. Try again.",
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }
}
