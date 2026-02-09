import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import '../auth/login/LoginController.dart';


class AttendanceController extends GetxController {
  /// ===================== STATE =====================
  final RxBool isInsideOffice = false.obs;
  final RxBool isClockedIn = false.obs;
  final Rx<Position?> currentPosition = Rx<Position?>(null);
  final Rx<DateTime?> clockInTime = Rx<DateTime?>(null);
  final RxBool isOfficeLoaded = false.obs;


  final RxMap<String, dynamic> monthlySummary = <String, dynamic>{}.obs;

  //Home status checking
  final RxString todayStatus = 'absent'.obs;
  final RxString clockInText = ''.obs;

  double officeLat = 0;
  double officeLng = 0;
  double officeRadius = 0;

  // New variables for time constraints
  String officeTimeStr = "09:00 AM"; // Default fallback
  String lateScheduleStr = "10:00 AM"; // Default fallback
  int timeRelaxMin = 10; // Default fallback

  static const int workingHours = 7;
  StreamSubscription<Position>? _locationSub;
  StreamSubscription<DocumentSnapshot>? _todaySub;



  Future<void> _boot() async {
    if (teacherId.isEmpty) return;
    // Prevent double loading if already loaded
    if (isOfficeLoaded.value) return; 

    await fetchOfficeLocation();
    listenTodayAttendance();
    listenMonthlySummary(); 
    listenLiveLeaves(); // Live updates for leaves
    // await _loadTodayStatus();
    await _initLocation();
  }

  /// ===================== MONTHLY SUMMARY =====================
  void listenMonthlySummary() {
    FirebaseFirestore.instance
        .collection('teachers')
        .doc(teacherId)
        .collection('clock_logs')
        .doc(currentMonthId)
        .collection('summary')
        .doc('monthly_summary')
        .snapshots()
        .listen((doc) {
      if (doc.exists) {
        monthlySummary.value = doc.data() as Map<String, dynamic>;
      } else {
        // Initialize if not exists (UI will handle empty/loading)
        monthlySummary.value = {
          'totalDays': 0,
          'presentDays': 0,
          'lateDays': 0,
          'absentDays': 0,
          'leaveDays': 0,
          'attendancePct': 0,
        };
      }
    });
  }

  void listenLiveLeaves() {
    FirebaseFirestore.instance
        .collection('teachers')
        .doc(teacherId)
        .collection('leave_requests')
        .snapshots()
        .listen((snapshot) {
       // Whenever a leave request changes (added, modified to approved), update stats
       // We debounce slightly or just call it.
       updateMonthlyStats();
    });
  }

  Future<void> updateMonthlyStats() async {
    final logsParams = await FirebaseFirestore.instance
        .collection('teachers')
        .doc(teacherId)
        .collection('clock_logs')
        .doc(currentMonthId)
        .collection('daily_logs')
        .get();

    int present = 0;
    int late = 0;
    int absent = 0;
    int leave = 0;

    for (var doc in logsParams.docs) {
      final data = doc.data();
      final status = data['status'] ?? '';
      final remarks = data['remarks'] ?? '';

      if (status == 'present') {
        present++;
        // Check if late (assuming Late is a remark on Present status)
        if (remarks == 'Late') {
          late++;
        }
      } else if (status == 'absent') {
        absent++;
      } else if (status == 'leave') {
        leave++;
      }
    }

    // Total days = Days in the month (28, 30, 31)
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final total = daysInMonth; // Monthly Capacity

    // --- LEAVE CALCULATION ---
    final leaveSnapshot = await FirebaseFirestore.instance
        .collection('teachers')
        .doc(teacherId)
        .collection('leave_requests')
        .where('isapproved', isEqualTo: true)
        .get();
        
    int approvedLeaveDaysCheck = 0;
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);

    for (var doc in leaveSnapshot.docs) {
      final data = doc.data();
      try {
         // Parse "from" and "to" strings "YYYY-MM-DD"
         final fromStr = data['from'];
         final toStr = data['to'];
         if (fromStr != null && toStr != null) {
            final start = DateTime.parse(fromStr);
            final end = DateTime.parse(toStr);
            
            // Check overlap with current month
            // Max(start, firstDay) <= Min(end, lastDay)
            final overlapStart = start.isAfter(firstDayOfMonth) ? start : firstDayOfMonth;
            final overlapEnd = end.isBefore(lastDayOfMonth) ? end : lastDayOfMonth;
            
            if (!overlapStart.isAfter(overlapEnd)) {
               // Calculate days inclusive
               final days = overlapEnd.difference(overlapStart).inDays + 1;
               approvedLeaveDaysCheck += days;
            }
         }
      } catch (e) {
        print("Error parsing leave date: $e");
      }
    }

    leave = approvedLeaveDaysCheck;

    // Calculate Percentage
    // (Present / Total Days in Month) * 100.
    int pct = 0;
    if (total > 0) {
      pct = ((present / total) * 100).round();
    }

    await FirebaseFirestore.instance
        .collection('teachers')
        .doc(teacherId)
        .collection('clock_logs')
        .doc(currentMonthId)
        .collection('summary')
        .doc('monthly_summary')
        .set({
      'month': currentMonthId,
      'monthName': currentMonthName,
      'totalDays': total, // Now represents days in month
      'presentDays': present,
      'lateDays': late,
      'absentDays': absent,
      'leaveDays': leave,
      'attendancePct': pct,
      'lastCalculated': FieldValue.serverTimestamp(),
    });
  }



  /// ===================== CLOCK IN =====================
  Future<void> clockIn() async {
    if (!isInsideOffice.value) {
      Get.snackbar("Denied", "You must be inside office");
      return;
    }


    final ref = FirebaseFirestore.instance
        .collection('teachers')
        .doc(teacherId)
        .collection('clock_logs')
        .doc(currentMonthId)
        .collection('daily_logs')
        .doc(todayId);

    if ((await ref.get()).exists) {
      Get.snackbar("Denied", "You have Already clocked in today");
      return;
    }

    final now = DateTime.now();

    // 1. Check Office Start Time
    final officeStart = _parseTime(officeTimeStr, now);
    if (officeStart == null) {
      Get.snackbar("Error", "Invalid office time configuration");
      return;
    }

    if (now.isBefore(officeStart)) {
      Get.snackbar("Wait", "Office time has not started yet ($officeTimeStr)");
      return;
    }

    // 2. Check Late Schedule Limit
    final lateScheduleLimit = _parseTime(lateScheduleStr, now);
    if (lateScheduleLimit != null) {
       // If user is LATER than the allowed late schedule, block them?
       if (now.isAfter(lateScheduleLimit)) {
          Get.snackbar("Denied", "You are too late to check in (Limit: $lateScheduleStr)");
          return;
       }
    }

    // 3. Check for Late Remark
    String remarks = "No";
    final lateThreshold = officeStart.add(Duration(minutes: timeRelaxMin));
    
    if (now.isAfter(lateThreshold)) {
      remarks = "Late";
    }

    await ref.set({
      "date": Timestamp.fromDate(
        DateTime(now.year, now.month, now.day),
      ),
      "clockIn": _formatTime(now),
      "clockInAt": Timestamp.fromDate(now),
      "clockOut": null,
      "clockOutAt": null,
      "status": "present",
      "remarks": remarks, // "Late" or "No"
      "officeLat": officeLat,
      "officeLng": officeLng,
      "radius": officeRadius,
      "teacherId": teacherId,
      "createdAt": FieldValue.serverTimestamp(),
    });

    isClockedIn.value = true;
    clockInTime.value = now;

    // Update stats
    updateMonthlyStats();
  }

  /// ===================== CLOCK OUT =====================
  Future<void> clockOut() async {
    if (!isInsideOffice.value) {
      Get.snackbar("Denied", "Return inside office");
      return;
    }
    await _doClockOut("Manual Clock Out");
  }

  /// ===================== AUTO CLOCK OUT =====================
  Future<void> _checkAutoClockOut() async {
    final ref = FirebaseFirestore.instance
        .collection('teachers')
        .doc(teacherId)
        .collection('clock_logs')
        .doc(currentMonthId)
        .collection('daily_logs')
        .doc(todayId);

    final doc = await ref.get();
    if (!doc.exists || doc['clockOutAt'] != null) return;

    final clockInAt =
    (doc['clockInAt'] as Timestamp).toDate();

    if (DateTime.now()
        .difference(clockInAt)
        .inHours >=
        workingHours) {
      await _doClockOut("Auto Clock Out");
    }
  }

  Future<void> _doClockOut(String remark) async {
    final now = DateTime.now();

    await FirebaseFirestore.instance
        .collection('teachers')
        .doc(teacherId)
        .collection('clock_logs')
        .doc(currentMonthId)
        .collection('daily_logs')
        .doc(todayId)
        .update({
      "clockOut": _formatTime(now),
      "clockOutAt": Timestamp.fromDate(now),
      "remarks": remark,
      "updatedAt": FieldValue.serverTimestamp(),
    });

    isClockedIn.value = false;
    clockInTime.value = null;

    updateMonthlyStats();
  }


  /// ===================== HELPERS =====================
  String get teacherId =>
      Get.find<LoginController>().userId.value;

  String get todayId {
    final now = DateTime.now();
    return "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  }

  String get currentMonthId {
    final now = DateTime.now();
    return "${now.year}-${now.month.toString().padLeft(2, '0')}";
  }

  String get currentMonthName {
    final now = DateTime.now();
    const months = [
      "January", "February", "March", "April", "May", "June",
      "July", "August", "September", "October", "November", "December"
    ];
    return months[now.month - 1];
  }

  String get greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good Morning";
    if (hour < 17) return "Good Afternoon";
    return "Good Evening";
  }

  bool get canClockIn {
    final now = DateTime.now();
    final noon = DateTime(now.year, now.month, now.day, 12);
    return now.isBefore(noon);
  }

  /// ===================== INIT =====================
  @override
  void onInit() {
    super.onInit();
    // 1. Try to find LoginController safely
    // We assume LoginController is likely already in memory or will be shortly.
    // If not, this might throw if called too early. 
    // Ideally dependency injection order should be ensured.
    final loginCtrl = Get.find<LoginController>();
    
    // 2. Listen to userId changes
    ever(loginCtrl.userId, (String id) {
      if (id.isNotEmpty) {
        _boot();
      }
    });

    // 3. Initial check
    if (loginCtrl.userId.value.isNotEmpty) {
      _boot();
    }
  }



  @override
  void onClose() {
    _todaySub?.cancel();
    _locationSub?.cancel();
    super.onClose();
  }

  /// ===================== OFFICE LOCATION =====================
  Future<void> fetchOfficeLocation() async {
    final doc = await FirebaseFirestore.instance
        .collection('teachers')
        .doc(teacherId)
        .collection('settings')
        .doc('office')
        .get();

    if (!doc.exists) {
      Get.snackbar("Error", "Office location not configured");
      return;
    }

    officeLat = (doc['lat'] as num).toDouble();
    officeLng = (doc['lng'] as num).toDouble();
    officeRadius = (doc['radius'] as num).toDouble();
    
    // Read time settings
    final data = doc.data() as Map<String, dynamic>;
    if (data.containsKey('officetime')) {
      officeTimeStr = data['officetime'];
    }
    if (data.containsKey('lateschedule')) {
      lateScheduleStr = data['lateschedule'];
    }
    if (data.containsKey('timerelax')) {
       // Handle both string and int just in case
       var val = data['timerelax'];
       if (val is int) {
         timeRelaxMin = val;
       } else if (val is String) {
         timeRelaxMin = int.tryParse(val) ?? 10;
       }
    }

    isOfficeLoaded.value = true;


  }

  /// ===================== LOCATION =====================
  Future<void> _initLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      Get.snackbar("Error", "Location service disabled");
      return;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      Get.snackbar("Error", "Location permission permanently denied");
      return;
    }

    _locationSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    ).listen((position) {

      currentPosition.value = position;

      // ⛔ CRITICAL GUARD
      if (!isOfficeLoaded.value) return;

      final distance = _calculateDistance(
        position.latitude,
        position.longitude,
        officeLat,
        officeLng,
      );

      isInsideOffice.value = distance <= officeRadius;
    });
  }

  /// ===================== CLOCK IN =====================


  /// ===================== LOAD TODAY =====================
  void listenTodayAttendance() {
    final ref = FirebaseFirestore.instance
        .collection('teachers')
        .doc(teacherId)
        .collection('clock_logs')
        .doc(currentMonthId)
        .collection('daily_logs')
        .doc(todayId);

    _todaySub?.cancel();

    _todaySub = ref.snapshots().listen((doc) async {
      final now = DateTime.now();
      final eightAM = DateTime(now.year, now.month, now.day, 8);
      final twelvePM = DateTime(now.year, now.month, now.day, 12);

      // ❌ NO RECORD YET
      if (!doc.exists) {
        if (now.isBefore(eightAM)) {
          todayStatus.value = 'pending'; // before 8 AM
        } else if (now.isAfter(twelvePM)) {
          todayStatus.value = 'absent';

          // Auto mark absent (once)
          await ref.set({
            'status': 'absent',
            'date': Timestamp.fromDate(
                DateTime(now.year, now.month, now.day)),
            'teacherId': teacherId,
            'createdAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        } else {
          todayStatus.value = 'absent';
        }
        return;
      }

      // ✅ RECORD EXISTS
      todayStatus.value = doc['status'] ?? 'absent';

      if (doc['clockInAt'] != null) {
        clockInTime.value =
            (doc['clockInAt'] as Timestamp).toDate();
        clockInText.value = doc['clockIn'] ?? '';
      }

      isClockedIn.value =
          doc['clockOutAt'] == null &&
              todayStatus.value == 'present';
    });
  }

  // Future<void> _loadTodayStatus() async {
  //   final doc = await FirebaseFirestore.instance
  //       .collection('teachers')
  //       .doc(teacherId)
  //       .collection('clock_logs')
  //       .doc(todayId)
  //       .get();
  //
  //   if (!doc.exists) return;
  //
  //   if (doc['clockOutAt'] == null) {
  //     isClockedIn.value = true;
  //     clockInTime.value =
  //         (doc['clockInAt'] as Timestamp).toDate();
  //   }
  // }

  /// ===================== UTILS =====================
  String _formatTime(DateTime dt) {
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final ampm = dt.hour >= 12 ? "PM" : "AM";
    return "$hour:${dt.minute.toString().padLeft(2, '0')} $ampm";
  }

  /// Parses "08:30 AM" or "8:30 AM" into a DateTime on [baseDate]
  DateTime? _parseTime(String timeStr, DateTime baseDate) {
    try {
      final parts = timeStr.trim().split(" ");
      if (parts.length != 2) return null; // Expected "08:30" "AM"

      final timeParts = parts[0].split(":");
      if (timeParts.length != 2) return null;

      int hour = int.parse(timeParts[0]);
      int minute = int.parse(timeParts[1]);
      String ampm = parts[1].toUpperCase();

      if (ampm == "PM" && hour != 12) {
        hour += 12;
      } else if (ampm == "AM" && hour == 12) {
        hour = 0;
      }

      return DateTime(baseDate.year, baseDate.month, baseDate.day, hour, minute);
    } catch (e) {
      print("Error parsing time: $timeStr -> $e");
      return null;
    }
  }

  double _calculateDistance(
      double lat1,
      double lon1,
      double lat2,
      double lon2) {
    const earthRadius = 6371000;
    final dLat = _degToRad(lat2 - lat1);
    final dLon = _degToRad(lon2 - lon1);

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_degToRad(lat1)) *
            cos(_degToRad(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);

    return earthRadius * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  double _degToRad(double deg) => deg * pi / 180;
}




///Clock In
// void clockIn() {
//   if (!isInsideOffice.value) {
//     Get.snackbar("Denied", "You must be inside office");
//     return;
//   }
//
//   if (!canClockIn) {
//     Get.snackbar("Too Late", "You are too late");
//     return;
//   }
//
//   isClockedIn.value = true;
//   clockInTime.value = DateTime.now();
//
//   autoClockOutTimer?.cancel();
//   autoClockOutTimer = Timer(
//     const Duration(hours: 7),
//     autoClockOut,
//   );
// }

///Clock out
// void clockOut() {
//   if (!isInsideOffice.value) {
//     Get.snackbar("Denied", "Return inside office to clock out");
//     return;
//   }
//
//   _reset();
// }