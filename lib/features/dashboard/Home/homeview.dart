import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:saifiapp/core/services/theme_service.dart';
import '../../../core/utils/app_colors.dart';
import '../../AllUiControllers/attendance_controller.dart';
import '../../AllUiControllers/studentsController.dart';
import '../../auth/login/LoginController.dart';
import '../Setting/profile.dart';
import '../../AllUiControllers/dashboard_controller.dart';
import 'AllLectures/All_LecturesController.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final LoginController controller = Get.put(LoginController());
    final LecturesController lectureController = Get.put(LecturesController());
    final AttendanceController attendanceCtrl = Get.put(AttendanceController());
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                /// 🔝 HEADER
                Row(
                  children: [
                    Obx(() {
                      if (controller.isProfileLoading.value) {
                        return shimmerCircle();
                      }

                      return CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.black,
                        backgroundImage: controller.pic.value.isNotEmpty
                            ? NetworkImage(controller.pic.value)
                            : const NetworkImage('https://i.pravatar.cc/150?img=3'),
                      );
                    }),
                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(            
                            'Welcome Back',
                            style: GoogleFonts.manrope(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: Theme.of(context).textTheme.bodyMedium?.color,
                            ),
                          ),
                          Obx(() {
                            if (controller.isProfileLoading.value) {
                              return shimmerLine(width: 140, height: 18);
                            }

                            return Text(
                              controller.name.value,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.sora(
                                fontSize: 19,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(context).textTheme.bodyLarge?.color,
                              ),
                            );
                          }),
                        ],
                      ),
                    ),

                    // Removed Spacer

                    // Row for Theme Switch

                  ],
                ),

                const SizedBox(height: 20),

                /// 📍 TODAY ATTENDANCE
                const AttendanceStatusCard(),

                const SizedBox(height: 36),

                ///  TODAY PROGRESS
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                       Text(
                        'Today Progress',
                        style: GoogleFonts.sora(
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      InkWell(
                        onTap: (){
                          Get.toNamed('/AllLectures');
                        },
                        child: Text(
                          'View All',
                          style: GoogleFonts.manrope(
                            color: Colors.blue,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),
                Column(
                  children: [

                    /// Completed Course
                    Container(
                      width: double.infinity,
                      height: 100,
                      padding: const EdgeInsets.all(16),
                      decoration: cardDecoration(color: Colors.blue),
                      child: Obx(() => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Completed Courses", style: GoogleFonts.sora(fontWeight: FontWeight.bold, color: Colors.white)), // Always white on blue card
                          const SizedBox(height: 8),
                          Text(
                            "${lectureController.completedCourses.value} from ${lectureController.totalCourses.value}",
                            style: GoogleFonts.manrope(
                                fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ],
                      )),
                    ),

                  ],
                ),

                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.only(left: 12,bottom: 12),
                  child: Text(
                    "Today's Attendance",
                    style: GoogleFonts.sora(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                /// 📅 MONTHLY OVERVIEW
                Obx(() {
                  final summary = attendanceCtrl.monthlySummary;
                  final total = summary['totalDays'] ?? 0;
                  final present = summary['presentDays'] ?? 0;
                  final late = summary['lateDays'] ?? 0;
                  final attendancePct = summary['attendancePct'] ?? 0;

                  return Column(
                    children: [
                      _glassCard(
                        context,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${attendanceCtrl.currentMonthName} Overview',
                              style: GoogleFonts.sora(color: Theme.of(context).textTheme.bodyLarge?.color, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: total > 0 ? (present / total) : 0.0,
                              backgroundColor: isDark ? Colors.white12 : Colors.grey.withOpacity(0.2),
                              color: Colors.greenAccent,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '$present / $total days present ($attendancePct%)',
                              style: TextStyle(
                                  color: Theme.of(context).textTheme.bodyMedium?.color, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      _glassCard(
                        context,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                             Text(
                              'Days Present',
                              style: GoogleFonts.sora(color: Theme.of(context).textTheme.bodyLarge?.color, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: total > 0 ? (present / total) : 0.0,
                              backgroundColor: isDark ? Colors.white12 : Colors.grey.withOpacity(0.2),
                              color: Colors.blueAccent,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '$present days',
                              style: TextStyle(
                                  color: Theme.of(context).textTheme.bodyMedium?.color, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      _glassCard(
                        context,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                             Text(
                              'Late Arrivals',
                              style: GoogleFonts.sora(color: Theme.of(context).textTheme.bodyLarge?.color, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: total > 0 ? (late / total) : 0.0,
                              backgroundColor: isDark ? Colors.white12 : Colors.grey.withOpacity(0.2),
                              color: Colors.orangeAccent,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '$late days',
                              style: TextStyle(
                                  color: Theme.of(context).textTheme.bodyMedium?.color, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 🔹 GLASS CARD
  Widget _glassCard(BuildContext context, {required Widget child}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: isDark ? AppColors.glassDark : Colors.white,
        border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade200),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: child,
    );
  }

  /// 🔹 MINI CARD
  Widget _miniCard(BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
  }) {
    return _glassCard(
      context,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.blueAccent),
          const SizedBox(height: 10),
          Text(
            value,
            style: GoogleFonts.sora(
              color: Theme.of(context).textTheme.bodyLarge?.color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: GoogleFonts.manrope(color: Theme.of(context).textTheme.bodyMedium?.color),
          ),
        ],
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


class AttendanceStatusCard extends StatelessWidget {
  const AttendanceStatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    final AttendanceController ctrl = Get.find<AttendanceController>();
    final DashboardController dashCtrl = Get.find<DashboardController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Obx(() {
      final status = ctrl.todayStatus.value;
      final isClockedIn = ctrl.isClockedIn.value;

      // ================= STATUS =================
      Color statusColor;
      String statusText;
      String messageText = '';

      if (status == 'pending') {
        statusColor = Colors.blueAccent;
        statusText = 'PENDING';
        messageText = 'You have not marked today attendance';
      } else if (status == 'present') {
        if (isClockedIn) {
          statusColor = Colors.greenAccent;
          statusText = 'PRESENT';
          if (ctrl.clockInText.isNotEmpty) {
            messageText = 'You are Checked In at ${ctrl.clockInText.value}';
          }
        } else {
          // ✅ Clocked Out State
          statusColor = Colors.tealAccent;
          statusText = 'COMPLETED';
          messageText = 'You have clocked out for today';
        }
      } else if (status == 'leave') {
        statusColor = Colors.orangeAccent;
        statusText = 'LEAVE';
        messageText = 'You are on leave today';
      } else {
        statusColor = Colors.redAccent;
        statusText = 'ABSENT';
        messageText = 'You are not clocked in';
      }

      // ================= BUTTON =================
      String buttonText;
      VoidCallback? onTap;
      List<Color> buttonColors;

      if (status == 'pending') {
        // 👉 Redirect only (Clock-In handled elsewhere)
        buttonText = 'Clock In';
        onTap = () => dashCtrl.changeTabIndex(0);
        buttonColors = const [
          Color(0xFF3D7BFF),
          Color(0xFF00C6FF),
        ];
      } else if (status == 'present') {
        if (isClockedIn) {
          // 👉 Clock-Out happens here
          buttonText = 'Clock Out';
          onTap = ctrl.clockOut;
          buttonColors = [Colors.redAccent, Colors.deepOrange];
        } else {
          // ✅ Already Clocked Out
          buttonText = 'Clocked Out';
          onTap = null;
          buttonColors = [Colors.grey.withOpacity(0.4), Colors.grey.withOpacity(0.4)];
        }
      } else {
        buttonText = 'Locked';
        onTap = null;
        buttonColors = [Colors.grey.withOpacity(0.4), Colors.grey.withOpacity(0.4)];
      }

      // ================= UI =================
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: isDark ? AppColors.glassDark : Colors.white,
            border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade200),
            boxShadow: [
              if (!isDark)
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
            ]
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Today's Attendance",
              style: GoogleFonts.manrope(color: Theme.of(context).textTheme.bodyMedium?.color, fontSize: 13),
            ),
            const SizedBox(height: 10),

            Row(
              children: [
                /// LEFT SIDE (TEXT)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        statusText,
                        style: GoogleFonts.sora(
                          color: statusColor,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      if (messageText.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          messageText,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.manrope(
                            color: Theme.of(context).textTheme.bodyMedium?.color,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: Opacity(
                opacity: onTap == null ? 0.6 : 1,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    gradient: LinearGradient(colors: buttonColors),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(30),
                      onTap: onTap,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                        ),
                        child: Text(
                          buttonText,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.manrope(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

