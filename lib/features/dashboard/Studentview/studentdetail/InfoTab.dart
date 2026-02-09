import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/utils/studentModel.dart';

class InformationTab extends StatelessWidget {
  const InformationTab({super.key});

  @override
  Widget build(BuildContext context) {
    final Student student = Get.arguments;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _InfoSection(
          title: "Parent Details",
          children: [
            InfoTile(
              icon: Icons.person_outline,
              label: "Father Name",
              value: student.studentName,
            ),
            InfoTile(
              icon: Icons.person_outline,
              label: "Father Name",
              value: student.fatherName,
            ),
          ],
        ),

        const SizedBox(height: 16),

        _InfoSection(
          title: "Contact Information",
          children: [
            InfoTile(
              icon: Icons.phone_outlined,
              label: "Phone",
              value: student.phone,
            ),
            InfoTile(
              icon: Icons.email_outlined,
              label: "Email",
              value: "Not Required",
            ),
            InfoTile(
              icon: Icons.location_on_outlined,
              label: "Address",
              value:
              student.address,
            ),
          ],
        ),

        const SizedBox(height: 16),

        _InfoSection(
          title: "Personal Info",
          children: [
            InfoTile(
              icon: Icons.cake_outlined,
              label: "Date of Birth",
              value: "28 February, 2006",
            ),
            InfoTile(
              icon: Icons.calendar_today_outlined,
              label: "Age",
              value: "15 years old",
            ),
          ],
        ),
      ],
    );
  }
}

class _InfoSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _InfoSection({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
        ],
        border: isDark ? null : Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.sora(
              color: isDark ? Colors.white70 : Colors.black54,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const InfoTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.blueAccent, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.manrope(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.manrope(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
