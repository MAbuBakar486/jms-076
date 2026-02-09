import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../AllUiControllers/StudentLeaveController.dart';


class StudentAttendanceView extends StatelessWidget {
  StudentAttendanceView({super.key});

  final controller = Get.put(StudentAttendanceController());

  Color statusColor(AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.present:
        return Colors.green;
      case AttendanceStatus.leave:
        return Colors.orange;
      case AttendanceStatus.absent:
        return Colors.red;
    }
  }

  String statusText(AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.present:
        return "Present";
      case AttendanceStatus.leave:
        return "Leave";
      case AttendanceStatus.absent:
        return "Absent";
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      // backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text("Student Attendance", style: TextStyle(color: isDark ? Colors.white : Colors.black)),
        leading: BackButton(color: isDark ? Colors.white : Colors.black),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              /// MARK ATTENDANCE BUTTON
              Obx(() => ElevatedButton(
                onPressed: controller.attendanceAlreadyMarked.value || controller.isEditing.value
                    ? null
                    : controller.startMarking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                  disabledBackgroundColor: Colors.grey.withOpacity(0.3),
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(
                  controller.attendanceAlreadyMarked.value ? "Today Attendance Marked" : "Mark Attendance",
                  style: TextStyle(
                      color: controller.attendanceAlreadyMarked.value ? Colors.white54 : Colors.black
                  ),
                ),
              )),
  
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1A1D23) : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    if (!isDark)
                      BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 4),
                  ]
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                         Text(
                          "Today Date :",
                          style: TextStyle(
                            color: isDark ? Colors.white70 : Colors.black54,
                            fontSize: 14,
                            fontFamily: 'playfair Display',
                            fontWeight: FontWeight.w700
                          ),
                        ),
                        Text(
                          controller.currentDate,
                          style: const TextStyle(
                            color: Color(0xFFD4AF37),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
  
                    // Status Row
                    Row(
                      children: [
                        // Present
                        Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: Color(0xFF4CAF50),
                              size: 18,
                            ),
                            SizedBox(width: 6),
                            Text(
                              "Present",
                              style: TextStyle(color: isDark? Colors.white: Colors.black),
                            ),
                          ],
                        ),
                        const SizedBox(width: 20),
  
                        // Leave
                        Row(
                          children: [
                            Icon(
                              Icons.circle,
                              color: Color(0xFFD4AF37),
                              size: 14,
                            ),
                            SizedBox(width: 6),
                            Text(
                              "Leave",
                              style: TextStyle(color: isDark? Colors.white: Colors.black),
                            ),
                          ],
                        ),
                        const SizedBox(width: 20),
  
                        // Absent
                        Row(
                          children: [
                            Icon(
                              Icons.circle,
                              color: Color(0xFFE53935),
                              size: 14,
                            ),
                            SizedBox(width: 6),
                            Text(
                              "Absent",
                              style: TextStyle(color: isDark? Colors.white: Colors.black),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16,),
              /// ADD / REMOVE STUDENT (Placeholder as logic not requested yet)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {},
                      child: const Text("Add Student"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {},
                      child: const Text("Remove Student"),
                    ),
                  ),
                ],
              ),
  
              const SizedBox(height: 20),
  
              /// STUDENT LIST
              Expanded(
                child: Obx(() => ListView.builder(
                  itemCount: controller.students.length,
                  itemBuilder: (_, index) {
                    final student = controller.students[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor:
                            statusColor(student.status),
                            child: Text(
                              student.name.isNotEmpty ? student.name[0] : "?",
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  student.name,
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 16),
                                ),
                                if (student.remarks != "No")
                                  Text(
                                    "Remark: ${student.remarks}",
                                    style: const TextStyle(
                                        color: Colors.white54, fontSize: 12),
                                  ),
                              ],
                            ),
                          ),
  
                          /// STATUS BUTTONS
                          if (controller.isEditing.value)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F172A), // Darker background for dropdown
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.white24),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<AttendanceStatus>(
                                  value: student.status,
                                  dropdownColor: const Color(0xFF1E293B),
                                  style: const TextStyle(color: Colors.white, fontSize: 14),
                                  icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                                  isDense: true,
                                  items: AttendanceStatus.values.map((AttendanceStatus s) {
                                    return DropdownMenuItem<AttendanceStatus>(
                                      value: s,
                                      child: Text(
                                        statusText(s),
                                        style: TextStyle(color: statusColor(s)),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (AttendanceStatus? newValue) {
                                    if (newValue != null) {
                                      controller.updateStatus(index, newValue);
                                    }
                                  },
                                ),
                              ),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: statusColor(student.status),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                statusText(student.status),
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                )),
              ),
  
              /// SAVE BUTTON
              const SizedBox(height: 10),
              Obx(() => ElevatedButton(
                onPressed: controller.isEditing.value
                    ? controller.saveAttendance
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark ? Colors.green.shade700 : Colors.black,
                  disabledBackgroundColor: Colors.grey.withOpacity(0.3),
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text("Save Attendance"),
              )),
              
              // Bottom Padding
              const SizedBox(height: 30),
            ],
          ),
        );
      }),
    );
  }
}

