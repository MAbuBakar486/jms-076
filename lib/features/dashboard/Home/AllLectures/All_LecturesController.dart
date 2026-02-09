import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../../../../core/utils/lectureModel.dart';
import '../../../auth/login/LoginController.dart';

class LecturesController extends GetxController {
  final LoginController loginCtrl = Get.find<LoginController>();

  // Observables for Stats
  var learningProgress = 0.0.obs;
  var completedCourses = 0.obs; // Delivered Lectures
  var totalCourses = 0.obs;     // Total Lectures
  
  // List of all lectures
  var allLectures = <LectureModel>[].obs;

  StreamSubscription? _lectureSub;

  @override
  void onInit() {
    super.onInit();
    // Wait for userId to be available
    if (loginCtrl.userId.value.isNotEmpty) {
      _listenToAllLectures();
    } else {
      ever(loginCtrl.userId, (String id) {
        if (id.isNotEmpty && _lectureSub == null) {
          _listenToAllLectures();
        }
      });
    }
  }

  @override
  void onClose() {
    _lectureSub?.cancel();
    super.onClose();
  }

  void _listenToAllLectures() {
    final teacherId = loginCtrl.userId.value;
    if (teacherId.isEmpty) return;

    _lectureSub = FirebaseFirestore.instance
        .collection('teachers')
        .doc(teacherId)
        .collection('lectures')
        .orderBy('date', descending: true)
        .snapshots()
        .listen((snapshot) {
      
      allLectures.value = snapshot.docs.map((doc) => LectureModel.fromDocument(doc)).toList();
      
      // Calculate Stats
      int total = allLectures.length;
      int delivered = allLectures.where((l) => l.status == 'Delivered').length;

      totalCourses.value = total;
      completedCourses.value = delivered;
      
      if (total > 0) {
        learningProgress.value = delivered / total;
      } else {
        learningProgress.value = 0.0;
      }
      
    }, onError: (e) {
      print("Error listening to lectures: $e");
    });
  }

  Future<void> markAsDelivered(String lectureId) async {
    final teacherId = loginCtrl.userId.value;
    try {
      await FirebaseFirestore.instance
          .collection('teachers')
          .doc(teacherId)
          .collection('lectures')
          .doc(lectureId)
          .update({
        'status': 'Delivered',
      });
      // UI updates automatically via stream
    } catch (e) {
      Get.snackbar("Error", "Failed to update status: $e");
    }
  }
}
