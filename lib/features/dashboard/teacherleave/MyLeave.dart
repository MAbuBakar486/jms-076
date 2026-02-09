import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../AllUiControllers/TeacherLeaveController.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../AllUiControllers/attendance_controller.dart';
import '../widgets/custome_Appbar.dart';



/// =======================
/// SCREEN
/// =======================
class MyLeavesScreen extends StatelessWidget {
  const MyLeavesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ApplyForLeave());
    // Ensure AttendanceController is available (it's put in ApplyForLeave, but let's be safe)
    final attendanceCtrl = Get.find<AttendanceController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      // backgroundColor: const Color(0xFF0F1115),
      appBar:  CustomAppBar(
        title: 'My Leaves',
        showBackButton: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          /// APPLY LEAVE BUTTON
          InkWell(
            onTap: (){
              Get.toNamed('/applyForLeave');
            },
            child: Container(
              height: 52,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: const LinearGradient(
                  colors: [Color(0xFFD4AF37), Color(0xFFB8962E)],
                ),
              ),
              child: const Center(
                child: Text(
                  "Apply for Leave",
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          /// REMAINING DAYS
          Container(
            padding: const EdgeInsets.all(16),
            decoration: _cardDecoration(context),
            child: Row(
              children: [
                const Icon(Icons.calendar_month, color: Colors.amber),
                const SizedBox(width: 12),
                Obx(() => Text(
                  "${controller.remainingLeaves.value} Days Remaining", // Used updated variable name
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black87
                  ),
                )),
                const Spacer(),
                const Icon(Icons.arrow_forward_ios, size: 14),
              ],
            ),
          ),

          const SizedBox(height: 20),

          /// STATISTICS HEADER
          Text(
            "Statistics View",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold,
             color: isDark ? Colors.white : Colors.black87),
          ),

          const SizedBox(height: 12),

          /// CIRCULAR STATS
          Obx(() {
            final summary = attendanceCtrl.monthlySummary;
            final totalDays = summary['totalDays'] ?? 1; // Avoid div by 0
            final present = summary['presentDays'] ?? 0;
            final absent = summary['absentDays'] ?? 0;
            final leave = summary['leaveDays'] ?? 0;

            // Calculate ratios for progress bars (0.0 to 1.0)
            double presentRatio = totalDays > 0 ? present / totalDays : 0.0;
            double absentRatio = totalDays > 0 ? absent / totalDays : 0.0;
            double leaveRatio = totalDays > 0 ? leave / totalDays : 0.0;

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  if (!isDark)
                    BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 4)
                ]
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _CircleStat(
                    label: "Present",
                    value: presentRatio,
                    color: Colors.green,
                    count: present,
                  ),
                  _CircleStat(
                    label: "Absent",
                    value: absentRatio,
                    color: Colors.red,
                    count: absent,
                  ),
                  _CircleStat(
                    label: "Leave",
                    value: leaveRatio,
                    color: Colors.orange,
                    count: leave,
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 24),

          /// REQUESTS HEADER
          Text(
            "Recent Requests",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87),
          ),

          const SizedBox(height: 12),

          StreamBuilder<QuerySnapshot>(
            stream: controller.leaveRequestsStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                 return const Center(child: Text("No leave requests found", style: TextStyle(color: Colors.grey)));
              }

              final docs = snapshot.data!.docs;

              return Column(
                children: docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final isApproved = data['isapproved'] == true;
                  final status = isApproved ? "Approved" : "Pending";
                  final statusColor = isApproved ? Colors.green : Colors.orange;
                  // Handle date parsing safely if string or timestamp
                  String dateStr = data['from'] ?? '';
                  
                  return _leaveTile(
                    icon: isApproved ? Icons.event_available : Icons.event_note,
                    title: data['Subject'] ?? 'Leave Request',
                    subtitle: "$dateStr • ${data['TotalLeaves']} Days",
                    status: status,
                    statusColor: statusColor,
                    context: context
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  /// =======================
  /// HELPERS
  /// =======================
  static BoxDecoration _cardDecoration(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: isDark ? const Color(0xFF1A1D23) : Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: isDark ? Colors.transparent : Colors.grey.shade300),
      boxShadow: [
        if (!isDark)
          BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 4),
      ]
    );
  }

  static Widget _leaveTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required String status,
    required Color statusColor,
    required BuildContext context
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(context),
      child: Row(
        children: [
          Icon(icon, color: Colors.amber),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black87)),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white54 : Colors.black54,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: TextStyle(color: statusColor, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _requestTile({
    required String name,
    required String date,
    required String status,
    required Color statusColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      // decoration: _cardDecoration(),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Colors.grey,
            child: Icon(Icons.person, color: Colors.black),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(
                date,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white54,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            status,
            style: TextStyle(
              color: statusColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Icon(Icons.chevron_right, size: 18),
        ],
      ),
    );
  }
}

/// =======================
/// CIRCULAR STAT WIDGET
/// =======================
class _CircleStat extends StatelessWidget {
  final String label;
  final double value;
  final int count; // Added count
  final Color color;

  const _CircleStat({
    required this.label,
    required this.value,
    required this.count, // Added count
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: [
        SizedBox(
          width: 70,
          height: 70,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: value,
                strokeWidth: 6,
                backgroundColor: Colors.grey.shade800,
                valueColor: AlwaysStoppedAnimation(color),
              ),
              Center(
                child: Text(
                  count.toString(), // Show count
                  style: TextStyle(
                    color: isDark? Colors.white: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}
