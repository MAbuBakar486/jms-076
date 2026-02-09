import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:google_fonts/google_fonts.dart';

class FeesTab extends StatelessWidget {
  const FeesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        SizedBox(height: 16),
        _FeeFilter(),
        SizedBox(height: 16),
        _YearlySummary(),
        SizedBox(height: 20),
        _FeeHeader(),
        SizedBox(height: 8),

        _FeeRow(month: "January", amount: 2000, paid: true),
        _FeeRow(month: "February", amount: 2000, paid: true),
        _FeeRow(month: "March", amount: 2000, paid: false),
        _FeeRow(month: "April", amount: 2000, paid: true),
        _FeeRow(month: "May", amount: 2000, paid: false),
        _FeeRow(month: "June", amount: 2000, paid: true),
        _FeeRow(month: "July", amount: 2000, paid: false),
        _FeeRow(month: "August", amount: 2000, paid: true),
        _FeeRow(month: "September", amount: 2000, paid: false),
        _FeeRow(month: "October", amount: 2000, paid: true),
        _FeeRow(month: "November", amount: 2000, paid: false),
        _FeeRow(month: "December", amount: 2000, paid: true),
        SizedBox(height: 50,),
      ],
    );
  }
}

class _FeeFilter extends StatelessWidget {
  const _FeeFilter();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        _FilterChip(label: "All", selected: true),
        SizedBox(width: 8),
        _FilterChip(label: "Paid"),
        SizedBox(width: 8),
        _FilterChip(label: "Unpaid"),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;

  const _FilterChip({required this.label, this.selected = false});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: selected
            ? Colors.blue
            : (isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade200),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: GoogleFonts.manrope(
          color: selected ? Colors.white : Colors.grey,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _YearlySummary extends StatelessWidget {
  const _YearlySummary();

  @override
  Widget build(BuildContext context) {
    // Gradient card looks good in both modes
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1F3C88), Color(0xFF1E88E5)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children:[
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Yearly Collected",
                style: GoogleFonts.manrope(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
              SizedBox(height: 6),
              Text(
                "24,000 PKR",
                style: GoogleFonts.sora(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Icon(Icons.account_balance_wallet,
              color: Colors.white, size: 32),
        ],
      ),
    );
  }
}

class _FeeHeader extends StatelessWidget {
  const _FeeHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            "Month",
            style: GoogleFonts.manrope(color: Colors.grey),
          ),
        ),
        Text(
          "Amount",
          style: GoogleFonts.manrope(color: Colors.grey),
        ),
      ],
    );
  }
}

class _FeeRow extends StatelessWidget {
  final String month;
  final int amount;
  final bool paid;

  const _FeeRow({
    required this.month,
    required this.amount,
    required this.paid,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Adjust status colors for better visibility in light vs dark mode
    final statusColor = paid 
        ? (isDark ? Colors.greenAccent : Colors.green) 
        : (isDark ? Colors.redAccent : Colors.red);

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(14),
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
        children: [
          Expanded(
            child: Text(
              month,
              style: GoogleFonts.manrope(
                color: isDark ? Colors.white : Colors.black87,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            "$amount PKR",
            style: GoogleFonts.sora(
              color: statusColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
