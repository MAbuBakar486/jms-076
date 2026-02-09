import 'package:cloud_firestore/cloud_firestore.dart';

class LectureModel {
  String id;
  String subject;
  String className;
  String status;
  String startTime;
  String endTime;
  Timestamp? date;
  Timestamp? createdAt;

  LectureModel({
    required this.id,
    required this.subject,
    required this.className,
    required this.status,
    required this.startTime,
    required this.endTime,
    this.date,
    this.createdAt,
  });

  factory LectureModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return LectureModel(
      id: doc.id,
      subject: data['subject'] ?? 'Unknown',
      className: data['class'] ?? '',
      status: data['status'] ?? 'Undelivered',
      startTime: data['startTime'] ?? '',
      endTime: data['endTime'] ?? '',
      date: data['date'],
      createdAt: data['createdAt'],
    );
  }
}
