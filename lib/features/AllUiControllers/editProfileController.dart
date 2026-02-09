import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../auth/login/LoginController.dart';

class EditProfileController extends GetxController {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();

  var profileImageFile = Rx<File?>(null);
  var profileImageUrl = "".obs;

  var isLoading = false.obs;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String? teacherDocId;

  @override
  void onInit() {
    super.onInit();
    fetchTeacherProfile();
  }

  /// 🔗 STEP 1: resolve teacherDocId from users/{uid}
  Future<void> fetchTeacherProfile() async {
    try {
      isLoading.value = true;

      final user = _auth.currentUser;
      if (user == null) throw "User not logged in";

      /// 1️⃣ Get mapping document
      final userDoc =
      await _db.collection('users').doc(user.uid).get();

      if (!userDoc.exists || !userDoc.data()!.containsKey('teacherDocId')) {
        throw "Teacher mapping not found";
      }

      teacherDocId = userDoc['teacherDocId'];

      /// 2️⃣ Fetch teacher document
      final teacherDoc = await _db
          .collection('teachers')
          .doc(teacherDocId)
          .get();

      if (!teacherDoc.exists) {
        throw "Teacher profile not found";
      }

      final data = teacherDoc.data()!;

      nameController.text = data['name'] ?? '';
      emailController.text = data['email'] ?? '';
      phoneController.text = data['teacherphone'] ?? '';
      profileImageUrl.value = data['pic'] ?? '';
    } catch (e) {
      Get.snackbar(
        "Error",
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// 🖼 Pick image
  Future<void> pickImage() async {
    final picker = ImagePicker();
    final XFile? image =
    await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);

    if (image != null) {
      profileImageFile.value = File(image.path);
    }
  }

  /// 💾 Save profile
  Future<void> saveProfile() async {
    if (isLoading.value || teacherDocId == null) return;

    try {
      isLoading.value = true;

      String imageUrl = profileImageUrl.value;

      // 1️⃣ Upload image if changed
      if (profileImageFile.value != null) {
        // TODO:
        // imageUrl = await uploadProfileImage(profileImageFile.value!, teacherDocId!);
      }

      // 2️⃣ Update Firestore
      await _db
          .collection('teachers')
          .doc(teacherDocId)
          .update({
        'name': nameController.text.trim(),
        'teacherphone': phoneController.text.trim(),
        'pic': imageUrl,
      });

      profileImageUrl.value = imageUrl;

      /// 🔁 SYNC GLOBAL STATE
      // Get.find<LoginController>().fetchUserData();
      final login = Get.find<LoginController>();
      login.name.value = nameController.text.trim();
      login.pic.value = imageUrl;


      Get.snackbar(
        "Success",
        "Profile updated successfully",
        snackPosition: SnackPosition.TOP,
      );
      await Future.delayed(const Duration(milliseconds: 2000));
      Get.back(closeOverlays: true);

      // Get.find<DashboardController>().changeTabIndex(4);
    } catch (e) {
      Get.snackbar(
        "Error",
        "Failed to update profile",
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.onClose();
  }
}






// class EditProfileController extends GetxController {
//   final nameController = TextEditingController();
//   final emailController = TextEditingController();
//
//   var profileImage = Rx<File?>(null);
//
//   @override
//   void onInit() {
//     super.onInit();
//
//     // Dummy data (replace with API / local storage)
//     nameController.text = "John Doe";
//     emailController.text = "john@example.com";
//   }
//
//   /// Pick Image
//   Future<void> pickImage() async {
//     final ImagePicker picker = ImagePicker();
//     final XFile? image = await picker.pickImage(source: ImageSource.gallery);
//
//     if (image != null) {
//       profileImage.value = File(image.path);
//     }
//   }
//
//   /// Save profile
//   void saveProfile() {
//     final name = nameController.text;
//
//     // API call / Firebase update here
//     print("Saved Name: $name");
//   }
//
//   @override
//   void onClose() {
//     nameController.dispose();
//     emailController.dispose();
//     super.onClose();
//   }
// }