import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AttendanceTab extends StatelessWidget {
  const AttendanceTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _Header(),
        const SizedBox(height: 16),

        _AttendanceCard(
          day: "17",
          month: "NOV",
          arrival: "08:10 AM",
          departure: "10:19 AM",
          present: true,
        ),
        _AttendanceCard(
          day: "16",
          month: "NOV",
          arrival: "08:10 AM",
          departure: "10:19 AM",
          present: true,
        ),
        _AttendanceCard(
          day: "15",
          month: "NOV",
          arrival: "08:10 AM",
          departure: "10:19 AM",
          present: true,
        ),
        _AttendanceCard(
          day: "14",
          month: "NOV",
          arrival: "00:00",
          departure: "00:00",
          present: false,
        ),
        _AttendanceCard(
          day: "13",
          month: "NOV",
          arrival: "08:10 AM",
          departure: "10:19 AM",
          present: true,
        ),
      ],
    );
  }
}

class _AttendanceCard extends StatelessWidget {
  final String day;
  final String month;
  final String arrival;
  final String departure;
  final bool present;

  const _AttendanceCard({
    required this.day,
    required this.month,
    required this.arrival,
    required this.departure,
    required this.present,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = present ? Colors.green : Colors.red;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(12),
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
      child: Row(
        children: [
          // Date badge
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: present
                  ? Colors.green.withOpacity(0.15)
                  : Colors.red.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  day,
                  style: GoogleFonts.sora(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
                Text(
                  month,
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    color: statusColor,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Arrival / Departure
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _TimeRow("Arrival", arrival),
                const SizedBox(height: 4),
                _TimeRow("Departure", departure),
              ],
            ),
          ),

          // Status
          Container(
            padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              present ? "Present" : "Absent",
              style: GoogleFonts.manrope(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
        ],
        border: isDark ? null : Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "November, 2025",
            style: GoogleFonts.sora(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const Icon(Icons.download, color: Colors.blue),
        ],
      ),
    );
  }
}

class _TimeRow extends StatelessWidget {
  final String label;
  final String time;

  const _TimeRow(this.label, this.time);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Text(
          "$label : ",
          style: GoogleFonts.manrope(
            color: Colors.grey,
            fontSize: 12,
          ),
        ),
        Text(
          time,
          style: GoogleFonts.manrope(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

