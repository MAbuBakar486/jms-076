import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../AllUiControllers/attendance_controller.dart';
import '../../AllUiControllers/dashboard_controller.dart';
import '../../AllUiControllers/studentsController.dart';
import '../../auth/login/LoginController.dart';
import '../Setting/profile.dart';

class TeacherDashboardView extends StatelessWidget {
  const TeacherDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final LoginController controller = Get.put(LoginController());
    final StudentsController studentController = Get.put(StudentsController());
    final AttendanceController ctrl = Get.find<AttendanceController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      // backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// HEADER
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Obx(() {
                              if (controller.isProfileLoading.value) {
                                return shimmerLine(width: 140, height: 18);
                              }
                              return Text(
                                "${controller.name.value}'s Dashboard",
                                style: GoogleFonts.playfair(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              )
                              ;
                            }),

                            const SizedBox(height: 4),
                            RichText(
                              text: TextSpan(
                                text: 'Today:  ',
                                style: GoogleFonts.manrope(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                    color: isDark ? Colors.white70 : Colors.black54
                                ),
                                children: <TextSpan>[
                                  TextSpan(
                                  text: DateFormat('dd, MMMM yyyy').format(DateTime.now()),
                                  style: TextStyle(
                                    color: isDark ? Colors.white : Colors.black87
                                  ),
                                ),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                      // Stack(
                      //   children: [
                      //     const Icon(Icons.notifications,
                      //         color: Colors.white, size: 26),
                      //     Positioned(
                      //       right: 0,
                      //       child: CircleAvatar(
                      //         radius: 8,
                      //         backgroundColor: Colors.red,
                      //         child: const Text(
                      //           "2",
                      //           style:
                      //           TextStyle(fontSize: 10, color: Colors.white),
                      //         ),
                      //       ),
                      //     )
                      //   ],
                      // )
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                /// MARK ATTENDANCE CARD
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFD4AF37), Color(0xFFB8962E)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      const Text("Mark Attendance",
                          style: TextStyle(
                              color: Colors.black, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Text("${ctrl.clockInText.value} ✓",
                          style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black)),
                      const SizedBox(height: 6),
                      const Text("Location Verified ✓",
                          style: TextStyle(color: Colors.black87)),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                /// MINI STATS
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    _MiniStat(title: ctrl.clockInText.value, value: "Today Check In"),
                    SizedBox(width: 10,),
                    _MiniStat(title: ctrl.clockInText.value, value: "Today Check Out"),
                    // _MiniStat(title: "Students", value: studentController.students.length.toString()),
                  ],
                ),

                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text("Quick Actions",
                      style: GoogleFonts.sora(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black87
                      ),
                      // TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                ),),
                /// MENU LIST
                SizedBox(height: 12,),
                InkWell(onTap: (){Get.find<DashboardController>().changeTabIndex(3);}, child: _MenuTile(
                  icon: Icons.people,
                  title: "My Total Students",
                  // trailing: studentController.students.length.toString(),
                )),
                SizedBox(height: 8,),
                InkWell(onTap: (){Get.toNamed("/studentAttendanceView");}, child: _MenuTile(icon: Icons.check_circle, title: "Student Attendance")),
                SizedBox(height: 8,),
                InkWell(onTap: (){Get.toNamed("/teacherLeave");}, child: _MenuTile(icon: Icons.history, title: "Attendance History")),

                // const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// MINI STAT WIDGET
class _MiniStat extends StatelessWidget {
  final String title;
  final String value;

  const _MiniStat({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 150,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          if (!isDark)
            BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 4, spreadRadius: 1)
        ]
      ),
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }
}

/// MENU TILE
class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? trailing;

  const _MenuTile(
      {required this.icon, required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: isDark ? Colors.transparent : Colors.white,
        border: Border.all(width: 1,color: isDark ? Colors.yellow : Colors.grey.shade300)
      ),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFFD4AF37)),
        title: Text(title, style: GoogleFonts.manrope(
          fontSize: 16,
          fontWeight: FontWeight.w500,
            color: isDark ? Colors.white : Colors.black87
        )),
        trailing: trailing != null
            ? Text(trailing!, style: const TextStyle(color: Colors.grey,fontSize: 18))
            : const Icon(Icons.arrow_forward_ios,
            size: 14, color: Colors.grey),
      ),
    );
  }
}


