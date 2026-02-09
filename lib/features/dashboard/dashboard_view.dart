import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:saifiapp/features/dashboard/Studentview/students.dart';
import 'package:saifiapp/features/dashboard/teacherleave/teacher.dart';
import 'attendance/attendance.dart';
import 'Home/homeview.dart' show HomeView;
import '../AllUiControllers/dashboard_controller.dart';
import 'widgets/custom_animated_bottom_bar.dart';
import 'Setting/profile.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: Colors.grey[100], // Removed to use Theme scaffoldBackgroundColor
      body: Stack(
        children: [
          NotificationListener<UserScrollNotification>(
            onNotification: (notification) {
              controller.updateNavbarVisibility(notification);
              return false; // Use true if you don't want it to bubble further
            },
            child: Obx(() => IndexedStack(
              index: controller.tabIndex.value,
              children: [
                const AttendanceView(),
                const TeacherDashboardView(),
                const HomeView(),
                const StudentsView(),
                const ProfileSettingsView(),
              ],
            )),
          ),
          
          // Floating Navbar
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: Obx(() => CustomAnimatedBottomBar(
              selectedIndex: controller.tabIndex.value,
              isVisible: controller.isNavbarVisible.value,
              onItemSelected: controller.changeTabIndex,
            )),
          ),
        ],
      ),
    );
  }

  Widget _buildDummyPage(String title, Color color) {
    return Container(
      color: color,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 100, top: 50), // Add padding for bottom bar
        itemCount: 50,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text('$title Item $index'),
            leading: CircleAvatar(child: Text('${index + 1}')),
          );
        },
      ),
    );
  }
}
