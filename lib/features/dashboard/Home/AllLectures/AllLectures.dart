import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../../widgets/custome_Appbar.dart';
import 'All_LecturesController.dart';

class AlllecturesStats extends StatelessWidget {
  final LecturesController controller = Get.put(LecturesController());


  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark? Colors.white12: Colors.black,
      appBar: CustomAppBar(title: 'Statics',),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// TOP CARDS
            Row(
              children: [
                /// Learning Progress
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: cardDecoration(),
                    child: Column(
                      children: [
                        const Text("Learning Progress", style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        Obx(() => CircularPercentIndicator(
                          radius: 45,
                          lineWidth: 8,
                          percent: controller.learningProgress.value,
                          center: Text(
                            "${(controller.learningProgress.value * 100).toInt()}%",
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          progressColor: Colors.deepPurple,
                          backgroundColor: Colors.grey.shade200,
                          circularStrokeCap: CircularStrokeCap.round,
                        )),
                        SizedBox(height: 10,),
                        Text(
                          "You have completed ${controller.completedCourses.value} Out of ${controller.totalCourses.value}",
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            /// ALL LECTURES HEADER
            const Text(
              "All Lectures",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),

            const SizedBox(height: 12),

            Expanded(
              child: Obx(() {
                 if (controller.allLectures.isEmpty) {
                   return const Center(child: Text("No lectures found", style: TextStyle(color: Colors.white)));
                 }

                 return ListView.builder(
                   itemCount: controller.allLectures.length,
                   itemBuilder: (context, index) {
                     final lecture = controller.allLectures[index];

                     final isDelivered = lecture.status == 'Delivered';

                     return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: cardDecoration(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                             Row(
                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
                               children: [
                                 Text("${lecture.subject} (${lecture.className})", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                 Text(lecture.status, style: TextStyle(color: isDelivered ? Colors.green : Colors.orange, fontSize: 12, fontWeight: FontWeight.bold)),
                               ],
                             ),
                             const SizedBox(height: 4),
                             Text("${lecture.startTime} - ${lecture.endTime}", style: const TextStyle(color: Colors.grey)),

                             const SizedBox(height: 12),

                             SizedBox(
                               width: double.infinity,
                               child: ElevatedButton(
                                 onPressed: isDelivered
                                     ? null
                                     : () => controller.markAsDelivered(lecture.id),
                                 style: ElevatedButton.styleFrom(
                                   backgroundColor: isDelivered ? Colors.green.withOpacity(0.2) : Colors.deepPurple,
                                   disabledBackgroundColor: Colors.green.withOpacity(0.2),
                                   shape: RoundedRectangleBorder(
                                     borderRadius: BorderRadius.circular(12),
                                   ),
                                 ),
                                 child: Text(
                                     isDelivered ? "Delivered" : "Mark as Delivered",
                                     style: TextStyle(color: isDelivered ? Colors.green : Colors.white),
                                 ),
                               ),
                             )
                          ],
                        ),
                     );
                   },
                 );
              }),
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration cardDecoration({Color? color}) {
    return BoxDecoration(
      color: color ?? Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.grey.withOpacity(0.15),
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }
}

/// Auto created docs for lectures
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
//
//
// class AlllecturesStats extends StatefulWidget {
//   const AlllecturesStats({super.key});
//
//   @override
//   State<AlllecturesStats> createState() => _AlllecturesStatsState();
// }
//
// class _AlllecturesStatsState extends State<AlllecturesStats> {
//   final String teacherId = "D9JSDwSjl8pjJFFes8al";
//   final List<String> subjects = ["English", "Urdu", "Math", "Science", "Islamiyat"];
//   final List<String> weekdays = ["monday", "tuesday", "wednesday", "thursday", "saturday", "sunday"];
//   final DateTime today = DateTime.now();
//
//   Future<void> createTimetableDocs() async {
//     final FirebaseFirestore firestore = FirebaseFirestore.instance;
//
//     // Loop through weekdays
//     for (String day in weekdays) {
//       // Loop through subjects (5 lectures per day)
//       for (int i = 0; i < subjects.length; i++) {
//         String subject = subjects[i];
//
//         // Calculate startTime
//         int startHour = 8 + ((i * 45) ~/ 60);
//         int startMinute = (i * 45) % 60;
//
//         int endHour = 8 + (((i + 1) * 45) ~/ 60);
//         int endMinute = ((i + 1) * 45) % 60;
//
//         String startTime = "${startHour.toString().padLeft(2, '0')}:${startMinute.toString().padLeft(2, '0')}";
//         String endTime = "${endHour.toString().padLeft(2, '0')}:${endMinute.toString().padLeft(2, '0')}";
//
//         // Create document
//         await firestore
//             .collection('teachers')
//             .doc(teacherId)
//             .collection('timetable')
//             .add({
//           "day": day,
//           "class": "Hifaz",
//           "subject": subject,
//           "startTime": startTime,
//           "endTime": endTime,
//           "status": "Undelivered",
//           "createdAt": Timestamp.now(),
//           "date": Timestamp.fromDate(today),
//           "teacherId": teacherId,
//         });
//       }
//     }
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text('30 Timetable docs created successfully!')),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Create Timetable Docs"),
//       ),
//       body: Center(
//         child: ElevatedButton(
//           onPressed: () async {
//             await createTimetableDocs();
//           },
//           child: const Text("Save Timetable"),
//         ),
//       ),
//     );
//   }
// }
