import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../routes/app_routes.dart';
import '../../../core/services/local_storage_service.dart';

class LoginController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final LocalStorageService storage = Get.find<LocalStorageService>();


  RxString name = ''.obs;
  RxString role = ''.obs;
  RxString pic = ''.obs;
  RxString userId = ''.obs;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  var isLoading = false.obs;
  RxBool isProfileLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    /// fallback: stop shimmer after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      isProfileLoading.value = false;
    });
    fetchUserData();
  }

  ///SignIn
  Future<void> onSignIn() async {
    if (emailController.text.isEmpty ||
        passwordController.text.isEmpty) {
      Get.snackbar("Error", "Email & password required");
      return;
    }

    try {
      isLoading.value = true;

      /// 1️⃣ Firebase Authentication
      UserCredential credential =
      await _auth.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      final user = credential.user;
      if (user == null) {
        throw "Authentication failed";
      }

      /// 2️⃣ Check teacher record in Firestore
      final teacherQuery = await _db
          .collection('teachers')
          .where('email', isEqualTo: user.email)
          .limit(1)
          .get();

      if (teacherQuery.docs.isEmpty) {
        await _auth.signOut();
        throw "No teacher record found";
      }

      /// 🔗 LINK auth.uid → teacherDocId (SAFE, ONE-TIME)
      final teacherDoc = teacherQuery.docs.first;
      final teacherDocId = teacherDoc.id;
      await _db
          .collection('users')
          .doc(user.uid)
          .set({
        'teacherDocId': teacherDocId,
        'role': teacherDoc['role'],   // optional but useful
      }, SetOptions(merge: true));

      final teacherData = teacherQuery.docs.first.data();

      if (teacherData['isActive'] != true) {
        await _auth.signOut();
        throw "Account disabled by admin";
      }

      /// 3️⃣ Save local state
      storage.setNotFirstTime();
      storage.setLoggedIn(true);

      await fetchUserData();
      /// 4️⃣ Go to Home
      Get.offAllNamed(Routes.dashboard);
    } catch (e) {
      Get.snackbar(
        "Login Failed",
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  ///Sign Out
  Future<void> logout() async {
    try {
      await _auth.signOut();     // 🔐 Firebase logout
      storage.logout();         // 💾 Local state clear
      Get.offAllNamed('/login');
    } catch (e) {
      Get.snackbar("Error", "Logout failed");
    }
  }

  ///fetch Name,pic
  Future<void> fetchUserData() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final query = await _db
        .collection('teachers')
        .where('email', isEqualTo: user.email)
        .limit(1)
        .get();

    if (query.docs.isNotEmpty) {
      final data = query.docs.first.data();
      userId.value = query.docs.first.id;
      name.value = data['name'] ?? '';
      role.value = data['role'] ?? '';
      pic.value = data['pic'] ?? '';
    }

    /// stop shimmer once data arrives
    isProfileLoading.value = false;
  }

}
