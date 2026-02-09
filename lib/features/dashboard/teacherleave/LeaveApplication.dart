import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../AllUiControllers/TeacherLeaveController.dart';

class LeaveApplicationScreen extends StatelessWidget {
  LeaveApplicationScreen({super.key});

  final controller = Get.put(LeaveController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Leave Application"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// Subject
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text("Subject", style: TextStyle(fontWeight: FontWeight.w600)),
                Text("10 / 50 char", style: TextStyle(color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: controller.subjectController,
              decoration: const InputDecoration(
                hintText: "Not Well Today !!!",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            /// Dates
            Row(
              children: [
                Expanded(
                  child: Obx(() => _DateField(
                    label: "Start Date",
                    date: controller.startDate.value,
                    onTap: () => controller.pickStartDate(context),
                  )),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Obx(() => _DateField(
                    label: "End Date",
                    date: controller.endDate.value,
                    onTap: () => controller.pickEndDate(context),
                  )),
                ),
              ],
            ),

            const SizedBox(height: 20),

            /// Description
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text("Description",
                    style: TextStyle(fontWeight: FontWeight.w600)),
                Text("10 / 500 char", style: TextStyle(color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: controller.descriptionController,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText:
                "Dear HR,\n\nI am not feeling well today so I won't be able to come today. Kindly grant me a leave. Thanks.",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            /// Apply Button
            Obx(() => SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: controller.isLoading.value ? null : () => controller.applyLeave(),
                style: ElevatedButton.styleFrom(
                   backgroundColor: const Color(0xFFD4AF37),
                   disabledBackgroundColor: Colors.grey,
                ),
                child: controller.isLoading.value 
                    ? const CircularProgressIndicator(color: Colors.black)
                    : const Text("APPLY FOR LEAVE", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
              ),
            )),


          ],
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final DateTime date;
  final VoidCallback onTap;

  const _DateField({
    required this.label,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "${date.day}/${date.month}/${date.year}",
                ),
                const Icon(Icons.calendar_today, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
