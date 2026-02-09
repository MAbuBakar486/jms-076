import 'package:cloud_firestore/cloud_firestore.dart';

class Student {
  final String id;
  final String studentId;
  final String teacherId;

  final String studentName;
  final String studentPic;

  final String regNo;
  final String admissionNumber;
  final String studentClass;
  final String academicYear;

  final String fatherName;
  final String phone;
  final String address;

  final String dateOfAdmission;
  final bool isActive;
  final DateTime createdAt;

  Student({
  required this.id,
  required this.studentId,
  required this.teacherId,
  required this.studentName,
  required this.studentPic,
  required this.regNo,
  required this.admissionNumber,
  required this.studentClass,
  required this.academicYear,
  required this.fatherName,
  required this.phone,
  required this.address,
  required this.dateOfAdmission,
  required this.isActive,
  required this.createdAt,
});

  factory Student.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};

    final createdAtRaw = data['createdAt'];

    return Student(
      id: doc.id,
      studentId: data['studentId'] ?? '',
      teacherId: data['teacherId'] ?? '', // optional now

      // Check both keys for name
      studentName: data['StudentName'] ?? data['name'] ?? 'Unknown',
      studentPic: data['studentPic'] ?? '',

      regNo: data['regNo'] ?? '',
      admissionNumber: data['admissionNumber'] ?? '',
      studentClass: data['studentClass'] ?? '',
      academicYear: data['academicYear'] ?? '',

      fatherName: data['fatherName'] ?? '',
      phone: data['phone'] ?? '',
      address: data['address'] ?? '',

      dateOfAdmission: data['dateOfAdmission'] ?? '',
      isActive: data['isActive'] ?? true,

      createdAt: createdAtRaw is Timestamp
          ? createdAtRaw.toDate()
          : DateTime.tryParse(createdAtRaw?.toString() ?? '') ?? DateTime.now(),
    );
  }
}
