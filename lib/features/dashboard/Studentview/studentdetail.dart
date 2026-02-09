import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/utils/studentModel.dart';
import 'studentdetail/InfoTab.dart';
import 'studentdetail/attendanceTab.dart';
import 'studentdetail/feetTab.dart';

class StudentProfileView extends StatelessWidget {
  StudentProfileView({super.key});

  final controller = Get.put(StudentController());

  @override
  Widget build(BuildContext context) {
    final Student student = Get.arguments;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: controller.tabs.length,
      child: Scaffold(
        // backgroundColor: Color(0xFF0B0F1A), // Removed
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverAppBar(
                leading: BackButton(color: isDark ? Colors.white : Colors.black),
                title: Text(
                  "Student Details",
                  style: GoogleFonts.sora(
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : Colors.black,
                  )
                ),
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                pinned: true,
                elevation: 0,
              ),

              SliverToBoxAdapter(
                child: _ProfileHeader(),
              ),

              SliverPersistentHeader(
                pinned: true,
                delegate: _TabBarDelegate(
                  TabBar(
                    indicatorColor: Colors.blue,
                    labelColor: Colors.blue,
                    unselectedLabelColor: Colors.grey,
                    tabs: controller.tabs
                        .map((e) => Tab(text: e))
                        .toList(),
                  ),
                ),
              ),
            ];
          },
          body: TabBarView(
            children: [
              const InformationTab(),
              const AttendanceTab(),
              FeesTab(),
            ],
          ),
        ),
      ),
    );
  }
}



class _ProfileHeader extends StatelessWidget {
  final Student student = Get.arguments;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
               Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: Colors.red,width: 2)
                ),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: CircleAvatar(
                    radius: 25,
                    //"https://i.pravatar.cc/150?img=3"
                    backgroundImage: NetworkImage(student.studentPic) ,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "${student.studentName}",
                    style: GoogleFonts.manrope(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: isDark ? Colors.white : Colors.black87
                    ),
                  ),
                  Text("Class : ${student.studentClass}", 
                      style: GoogleFonts.manrope(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: isDark ? Colors.white70 : Colors.black54
                      ),),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            children: [
              _InfoTile("Registration number", "Number. : ${student.regNo}"),
              _InfoTile("Academic year", student.academicYear),
              _InfoTile("Admission number", student.admissionNumber),
              _InfoTile("Date of admission", student.dateOfAdmission),
            ],
          ),
        ],
      ),
    );
  }
}


class _InfoTile extends StatelessWidget {
  final String title;
  final String value;

  const _InfoTile(this.title, this.value);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      padding: const EdgeInsets.only(left: 12),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.shade100,
        border: Border.all(color: isDark ? Colors.white24 : Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: TextStyle(fontSize: 12, color: isDark ? Colors.white70 : Colors.black54)),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87
              )),
        ],
      ),
    );
  }
}


class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _TabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(_) => false;
}



class StudentController extends GetxController {
  final tabs = ["Information", "Attendance", "Fees"];
}
