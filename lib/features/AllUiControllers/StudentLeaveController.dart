import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

enum AttendanceStatus { present, absent, leave }

class Student {
  final String id;
  final String name;
  AttendanceStatus status;
  String remarks;
  
  // For saving purpose
  Student({
    required this.id,
    required this.name,
    this.status = AttendanceStatus.present,
    this.remarks = "No",
  });
}

class StudentAttendanceController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  var isLoading = true.obs;
  var isEditing = false.obs;
  var attendanceAlreadyMarked = false.obs;
  var teacherDocId = ''.obs;
  
  var students = <Student>[].obs;
  
  // Hardcoded times as requested
  final String arrivalTime = "08:10";
  final String departureTime = "05:10";

  String get currentDate => DateFormat('dd-MM-yyyy').format(DateTime.now());
  String get currentDateDb => DateFormat('yyyy-MM-dd').format(DateTime.now());

  @override
  void onInit() {
    super.onInit();
    _initializeData();
  }

  Future<void> _initializeData() async {
    try {
      isLoading.value = true;
      User? user = _auth.currentUser;
      if (user == null) {
        Get.snackbar("Error", "User not logged in");
        return;
      }

      // 1. Fetch Teacher Doc ID
      final teacherQuery = await _db
          .collection('teachers')
          .where('email', isEqualTo: user.email)
          .limit(1)
          .get();

      if (teacherQuery.docs.isEmpty) {
        Get.snackbar("Error", "Teacher record not found");
        return;
      }

      teacherDocId.value = teacherQuery.docs.first.id;

      // 2. Fetch Students
      await fetchStudents();

      // 3. Check if attendance already marked for today (Optional, based on requirement)
      // Actually per student logic might be better but global check is requested "One time in a day"
      // We will check if ANY student has attendance marked for today to lock the "Mark Attendance" button initially if needed.
      // But for now, we follow the requirement: Only allow marking/saving once.
      // A better check is to see if we have already saved data for today.
      // However, usually we can load existing attendance if already marked.
      // Given "Mark student attendance only one time in a day", we should block if already done.
      
      // Let's check the first student to see if they have attendance today?
      // Or we can just set a flag locally.
      // Simplest approach: We check locally when user tries to start marking.
      // But to visually show it, let's allow "viewing" but not "editing" if done.

    } catch (e) {
      Get.snackbar("Error", "Failed to load data: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchStudents() async {
    if (teacherDocId.value.isEmpty) return;
    
    try {
      final studentsQuery = await _db
          .collection('teachers')
          .doc(teacherDocId.value)
          .collection('student1') // As per user path
          .get();

      final fetchedStudents = <Student>[];
      
      for (var doc in studentsQuery.docs) {
        final data = doc.data();
        final String name = data['StudentName'] ?? 'Unknown'; // Adjust field name if differs
        
        // CHECK IF ATTENDANCE ALREADY EXISTS FOR TODAY
        final attendanceDoc = await _db
            .collection('teachers')
            .doc(teacherDocId.value)
            .collection('student1')
            .doc(doc.id)
            .collection('studentsattendance')
            .doc(currentDateDb)
            .get();

        AttendanceStatus initialStatus = AttendanceStatus.present;
        String initialRemarks = "No";
        bool isMarked = false;

        if (attendanceDoc.exists) {
          isMarked = true;
          attendanceAlreadyMarked.value = true; // Lock global button if at least one is marked
          final attData = attendanceDoc.data()!;
          final statusStr = attData['status'] as String? ?? 'present';
          initialRemarks = attData['remarks'] as String? ?? 'No';
          
          if (statusStr == 'absent') initialStatus = AttendanceStatus.absent;
          else if (statusStr == 'leave') initialStatus = AttendanceStatus.leave;
        }

        fetchedStudents.add(Student(
          id: doc.id,
          name: name,
          status: initialStatus,
          remarks: initialRemarks,
        ));
      }
      
      students.assignAll(fetchedStudents);

    } catch (e) {
      print("Error fetching students: $e");
    }
  }

  void startMarking() {
    if (attendanceAlreadyMarked.value) {
      Get.snackbar("Info", "Attendance already marked for today.");
      return;
    }
    isEditing.value = true;
  }

  void updateStatus(int index, AttendanceStatus status) {
    if (!isEditing.value) return;
    
    if (status == AttendanceStatus.absent || status == AttendanceStatus.leave) {
      // Show Popup for remarks
      _showRemarkDialog(index, status);
    } else {
      // Present
      _setStudentStatus(index, status, "No");
    }
  }

  void _createRemarkDialog(int index, AttendanceStatus status) {
      // This logic will be handled in View or we can use Get.dialog here
      // But user asked to do it "when select absent/leave"
  }

  void _showRemarkDialog(int index, AttendanceStatus status) {
    final TextEditingController remarkController = TextEditingController();
    Get.defaultDialog(
      title: "Add Remarks",
      content: Column(
        children: [
          TextField(
            controller: remarkController,
            decoration: const InputDecoration(hintText: "Enter remarks (e.g. Sick)"),
          ),
        ],
      ),
      textConfirm: "OK",
      onConfirm: () {
        String remarks = remarkController.text.trim();
        if (remarks.isEmpty) remarks = "No"; // Default
        _setStudentStatus(index, status, remarks);
        Get.back();
      },
      onCancel: () {
        // Revert or do nothing? 
        // If cancel, maybe don't change status or default to present?
        // Let's just keep previous status or default present?
        // Current logic: Status update happens AFTER confirm.
      }
    );
  }

  void _setStudentStatus(int index, AttendanceStatus status, String remarks) {
    students[index].status = status;
    students[index].remarks = remarks;
    students.refresh();
  }

  Future<void> saveAttendance() async {
    isEditing.value = false;
    isLoading.value = true;

    try {
      final batch = _db.batch();

      for (var student in students) {
         final docRef = _db
            .collection('teachers')
            .doc(teacherDocId.value)
            .collection('student1')
            .doc(student.id)
            .collection('studentsattendance')
            .doc(currentDateDb);

         batch.set(docRef, {
           'date': currentDateDb,
           'status': student.status == AttendanceStatus.present ? 'present' : 
                     student.status == AttendanceStatus.absent ? 'absent' : 'leave',
           'remarks': student.remarks,
           'arrivalTime': arrivalTime, // Hardcoded
           'departureTime': departureTime, // Hardcoded
         });
      }

      await batch.commit();
      
      attendanceAlreadyMarked.value = true;
      Get.snackbar("Success", "Attendance saved successfully");

    } catch (e) {
      Get.snackbar("Error", "Failed to save attendance: $e");
      isEditing.value = true; // Re-enable editing on failure
    } finally {
      isLoading.value = false;
    }
  }
}
