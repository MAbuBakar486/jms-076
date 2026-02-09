import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import '../../../core/utils/studentModel.dart';
import '../../AllUiControllers/studentsController.dart';

class StudentsView extends StatelessWidget {
  const StudentsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StudentsController());
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
     // backgroundColor: const Color(0xFF0B0F1A), // Removed
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [

              /// 🔝 HEADER
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'All Students',
                      style: GoogleFonts.sora(
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              /// 🔍 SEARCH BAR
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search, color: isDark ? Colors.white54 : Colors.black54),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: controller.searchController,
                        style: GoogleFonts.manrope(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.white38 : Colors.black38
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search',
                          hintStyle: GoogleFonts.manrope(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                              color: isDark ? Colors.white38 : Colors.black38
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),

                    // Expanded(
                    //   child: TextField(
                    //     style: TextStyle(color: Colors.white),
                    //     decoration: InputDecoration(
                    //       hintText: 'Search',
                    //       hintStyle: TextStyle(color: Colors.white38),
                    //       border: InputBorder.none,
                    //     ),
                    //   ),
                    // ),
                    Text(
                      'All',
                      style: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
                    ),
                    Icon(Icons.keyboard_arrow_down, color: isDark ? Colors.white54 : Colors.black54),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              /// 👨‍🎓 STUDENT LIST
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: 8,
                      itemBuilder: (_, __) => const StudentTileSkeleton(),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: controller.refreshStudents,
                    color: Colors.white,
                    backgroundColor: Colors.blueAccent,
                    child: controller.filteredStudents.isEmpty
                        ? SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: SizedBox(
                              height: MediaQuery.of(context).size.height * 0.7,
                              child: const Center(
                                child: Text(
                                  'No students found',
                                  style: TextStyle(color: Colors.white54),
                                ),
                              ),
                            ),
                          )
                        : ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            itemCount: controller.filteredStudents.length,
                            itemBuilder: (_, index) {
                              return StudentTile(
                                student: controller.filteredStudents[index],
                              );
                            },
                          ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class StudentTile extends StatelessWidget {
  final Student student;

  const StudentTile({super.key, required this.student});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: () {
        Get.toNamed(
          '/studentDetails',
          arguments: student, // 👈 THIS IS THE KEY
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
          border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
          boxShadow: [
             if (!isDark)
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 4,
                spreadRadius: 1,
                offset: const Offset(0, 2),
              ),
          ]
        ),
        child: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                border: Border.all(width: 2, color: Colors.yellow),
                borderRadius: BorderRadius.circular(28)
              ),
              child: CircleAvatar(
                radius: 22,
                backgroundImage: student.studentPic.isNotEmpty
                    ? NetworkImage(student.studentPic)
                    : null,
                child: student.studentPic.isEmpty
                    ? Icon(Icons.person, color: isDark ? Colors.white : Colors.black54)
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    student.studentName,
                    style: GoogleFonts.manrope(
                        fontSize: 18,
                        fontWeight: FontWeight.w400,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  Text(
                    'Class ${student.studentClass}',
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: isDark ? Colors.white54 : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: isDark ? Colors.white38 : Colors.black38),
          ],
        ),
      ),
    );
  }
}








class StudentTileSkeleton extends StatelessWidget {
  const StudentTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.white.withOpacity(0.05),
      highlightColor: Colors.white.withOpacity(0.15),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white.withOpacity(0.08), width: 2),
          borderRadius: BorderRadius.circular(16),
          color: Colors.white.withOpacity(0.8),
        ),
        child: Row(
          children: [
            const CircleAvatar(radius: 22, backgroundColor: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 14,
                    width: double.infinity,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 10,
                    width: 80,
                    color: Colors.white,
                  ),
                ],
              ),
            ),

            const SizedBox(width: 24),
          ],
        ),
      ),
    );
  }
}



