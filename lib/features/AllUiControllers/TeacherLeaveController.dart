import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../auth/login/LoginController.dart';
import 'attendance_controller.dart';

/// =======================
/// CONTROLLER
/// =======================
class ApplyForLeave extends GetxController {
  final AttendanceController attendanceCtrl = Get.put(AttendanceController());
  final LoginController loginCtrl = Get.find<LoginController>();
  
  // Total Leaves allowed (Example: 12 per year) - could be fetched from settings
  final int totalAnnualLeaves = 12;

  Stream<QuerySnapshot> get leaveRequestsStream {
    return FirebaseFirestore.instance
        .collection('teachers')
        .doc(loginCtrl.userId.value)
        .collection('leave_requests')
        .orderBy('createdat', descending: true)
        .limit(10)
        .snapshots();
  }

  
  RxInt remainingLeaves = 0.obs; // This will show the calculated balance
  RxInt assignLeaves = 0.obs; // Total Quota
  RxInt approvedLeavesCount = 0.obs; // Total used

  @override
  void onInit() {
    super.onInit();
    _listenToProfile();
    _listenToApprovedLeaves();
  }

  void _listenToProfile() {
    FirebaseFirestore.instance
        .collection('teachers')
        .doc(loginCtrl.userId.value)
        .snapshots()
        .listen((doc) {
      if (doc.exists) {
        final data = doc.data();
        if (data != null) {
          // 1. Get Assigned Quota
          if (data.containsKey('AssignLeaves')) {
            var val = data['AssignLeaves'];
            if (val is int) {
              assignLeaves.value = val;
            } else if (val is String) {
              assignLeaves.value = int.tryParse(val) ?? 0;
            }
          }
          // Recalculate whenever quota changes
          _calculateAndSyncBalance();
        }
      }
    });
  }

  void _listenToApprovedLeaves() {
    FirebaseFirestore.instance
        .collection('teachers')
        .doc(loginCtrl.userId.value)
        .collection('leave_requests')
        .where('isapproved', isEqualTo: true)
        .snapshots()
        .listen((snapshot) {
      int totalDays = 0;
      for (var doc in snapshot.docs) {
         final data = doc.data();
         // Parse TotalLeaves string/int
         if (data.containsKey('TotalLeaves')) {
            var val = data['TotalLeaves'];
            int days = 0;
            if (val is int) days = val;
            if (val is String) days = int.tryParse(val) ?? 0;
            totalDays += days;
         }
      }
      approvedLeavesCount.value = totalDays;
      _calculateAndSyncBalance();
    });
  }

  void _calculateAndSyncBalance() {
    // Balance = Quota - Used
    int balance = assignLeaves.value - approvedLeavesCount.value;
    remainingLeaves.value = balance;

    // Sync to Firestore 'leftleaves'
    // We strictly use 'AssignLeaves' as the total quota source.
    FirebaseFirestore.instance
        .collection('teachers')
        .doc(loginCtrl.userId.value)
        .update({'leftleaves': balance})
        .onError((e, _) => print("Error updating leftleaves: $e"));
  }
}

class LeaveController extends GetxController {
  final LoginController loginCtrl = Get.find<LoginController>();
  
  final subjectController = TextEditingController();
  final descriptionController = TextEditingController();

  final startDate = DateTime.now().obs;
  final endDate = DateTime.now().obs;
  
  final RxBool isLoading = false.obs;

  void pickStartDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: startDate.value,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      startDate.value = picked;
      // Auto adjust end date if it's before start date
      if (endDate.value.isBefore(picked)) {
        endDate.value = picked;
      }
    }
  }

  void pickEndDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: endDate.value,
      firstDate: startDate.value,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      endDate.value = picked;
    }
  }

  Future<void> applyLeave() async {
    if (subjectController.text.isEmpty || descriptionController.text.isEmpty) {
      Get.snackbar("Error", "Please fill all fields");
      return;
    }

    try {
      isLoading.value = true;
      
      final days = endDate.value.difference(startDate.value).inDays + 1;
      final leaveData = {
        "approvedBy": "admin",
        "Description": descriptionController.text,
        "Subject": subjectController.text,
        "TotalLeaves": days.toString(),
        "createdat": FieldValue.serverTimestamp(),
        "from": "${startDate.value.year}-${startDate.value.month.toString().padLeft(2, '0')}-${startDate.value.day.toString().padLeft(2, '0')}",
        "to": "${endDate.value.year}-${endDate.value.month.toString().padLeft(2, '0')}-${endDate.value.day.toString().padLeft(2, '0')}",
        "isapproved": false,
        "reason": "pending",
      };

      await FirebaseFirestore.instance
          .collection('teachers')
          .doc(loginCtrl.userId.value)
          .collection('leave_requests')
          .add(leaveData);

      Get.back(); // Close screen
      Get.snackbar("Success", "Leave application submitted");
      
    } catch (e) {
      Get.snackbar("Error", "Failed to submit leave: $e");
    } finally {
      isLoading.value = false;
    }
  }
}