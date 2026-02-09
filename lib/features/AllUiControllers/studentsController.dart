import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import '../../core/utils/studentModel.dart';


class StudentsController extends GetxController {
  final students = <Student>[].obs;
  final filteredStudents = <Student>[].obs;
  final isLoading = true.obs;

  StreamSubscription? _studentSub;

  String? teacherDocId;

  final searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    _init();
    searchController.addListener(_filterStudents);
  }

  @override
  void onClose() {
    _studentSub?.cancel();
    searchController.dispose();
    super.onClose();
  }

  /// 🔑 STEP 1: get teacherDocId
  Future<void> _init() async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      teacherDocId = userDoc['teacherDocId'];

      /// 🔑 STEP 2: start listeners ONLY after ID exists
      _listenStudents();

    } catch (e) {
      isLoading.value = false;
      debugPrint('❌ Teacher mapping missing: $e');
    }
  }

  /// 👨‍🎓 STUDENTS
  void _listenStudents() {
    _studentSub?.cancel(); // ✅ cancel previous listener first

    _studentSub = FirebaseFirestore.instance
        .collection('teachers')
        .doc(teacherDocId)
        .collection('student1')
        .snapshots(includeMetadataChanges: true) // 🔥 instant local updates
        .listen((snapshot) {

      final list = snapshot.docs
          .map(Student.fromFirestore)
          .toList();

      students.assignAll(list);
      filteredStudents.assignAll(list);

      isLoading.value = false;

      debugPrint(
          '👨‍🎓 Students updated | '
              'docs: ${snapshot.docs.length} | '
              'fromCache: ${snapshot.metadata.isFromCache}'
      );
    });
  }

  /// 🔍 SEARCH
  void _filterStudents() {
    final query = searchController.text.toLowerCase();

    if (query.isEmpty) {
      filteredStudents.value = List.from(students);
    } else {
      filteredStudents.value = students.where((s) =>
      s.studentName.toLowerCase().contains(query) ||
          s.regNo.toLowerCase().contains(query) ||
          s.studentClass.toLowerCase().contains(query)
      ).toList();
    }
  }




  Future<void> refreshStudents() async {
    await _studentSub?.cancel();
    _listenStudents();
  }

}

