// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import '../../AllUiControllers/attendance_controller.dart';
// import '../../auth/login/LoginController.dart';
// import '../Setting/profile.dart';
//
// class AttendanceView extends StatefulWidget {
//   const AttendanceView({super.key});
//
//   @override
//   State<AttendanceView> createState() => _AttendanceViewState();
// }
//
// class _AttendanceViewState extends State<AttendanceView> {
//   final LoginController loginController = Get.put(LoginController());
//   final AttendanceController controller =
//   Get.put(AttendanceController());
//   GoogleMapController? _mapController;
//   Timer? _timer;
//   DateTime _now = DateTime.now();
//
//   @override
//   void initState() {
//     super.initState();
//     _timer = Timer.periodic(const Duration(seconds: 1), (_) {
//       setState(() => _now = DateTime.now());
//     });
//   }
//
//   @override
//   void dispose() {
//     _timer?.cancel();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F6FA),
//       body: Column(
//         children: [
//           /// ================= MAP + HEADER =================
//           Stack(
//             children: [
//               SizedBox(
//                 height: 320,
//                 child: Obx(() {
//                   final pos = controller.currentPosition.value;
//
//                   if (controller.isOfficeLoaded.value && _mapController != null) {
//                     _mapController!.animateCamera(
//                       CameraUpdate.newLatLngZoom(
//                         LatLng(controller.officeLat, controller.officeLng),
//                         _zoomForRadius(controller.officeRadius),
//                       ),
//                     );
//                   }
//                   return GoogleMap(
//                       onMapCreated: (c) => _mapController = c,
//                       initialCameraPosition: CameraPosition(
//                         target: pos != null
//                             ? LatLng(pos.latitude, pos.longitude)
//                             : const LatLng(31.32495, 73.42946),
//                         zoom: 16,
//                       ),
//                     myLocationEnabled: true,
//                     myLocationButtonEnabled: true,
//                     zoomControlsEnabled: false,
//
//                     circles: controller.isOfficeLoaded.value
//                         ? {
//                       Circle(
//                         circleId: const CircleId("office"),
//                         center: LatLng(
//                           controller.officeLat,
//                           controller.officeLng,
//                         ),
//                         radius: controller.officeRadius,
//                         strokeColor: Colors.blue,
//                         fillColor: Colors.blue.withOpacity(0.15),
//                       ),
//                     }
//                         : {},
//                   );
//                 }),
//               ),
//
//               /// USER AVATAR (TOP RIGHT)
//               Positioned(
//                 top: 50,
//                 right: 20,
//                 child: Container(
//                   width: 38,
//                   height: 38,
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(24),
//                     border: Border.all(color: Colors.black),
//                   ),
//                   child: const CircleAvatar(
//                     backgroundImage:
//                     NetworkImage("https://i.pravatar.cc/150?img=11"),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//
//           /// ================= BOTTOM CARD =================
//           Expanded(
//             child: Container(
//               width: double.infinity,
//               padding: const EdgeInsets.all(20),
//               decoration: const BoxDecoration(
//                 color: Color(0xFF013B46),
//                 borderRadius: BorderRadius.vertical(
//                   top: Radius.circular(30),
//                 ),
//               ),
//               child: Obx(() {
//                 return Column(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     /// GREETING
//                     Text(
//                       controller.greeting,
//                       style: const TextStyle(
//                         fontSize: 18,
//                         color: Colors.grey,
//                       ),
//                     ),
//
//                     const SizedBox(height: 6),
//
//                     /// USER NAME
//                     Obx(() {
//                       if (loginController.isProfileLoading.value) {
//                         return shimmerLine(width: 140, height: 18);
//                       }
//
//                       return Text(
//                         loginController.name.value,
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontSize: 22,
//                           fontWeight: FontWeight.bold,
//                           letterSpacing: 0.4,
//                         ),
//                       );
//                     }),
//
//                     const SizedBox(height: 10),
//
//                     /// DATE & TIME
//                     Text(
//                       _formattedNow(),
//                       style: const TextStyle(color: Colors.grey),
//                     ),
//
//                     const SizedBox(height: 16),
//
//                     /// CHECK-IN STATUS
//                     Text(
//                       controller.clockInTime.value != null
//                           ? "Checked in at ${_formatTime(controller.clockInTime.value!)}"
//                           : "Not Checked In",
//                       style: TextStyle(
//                         color: controller.clockInTime.value != null
//                             ? Colors.green
//                             : Colors.red,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//
//                     const SizedBox(height: 10),
//
//                     /// LOCATION STATUS
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(
//                           controller.isInsideOffice.value
//                               ? Icons.location_on
//                               : Icons.location_off,
//                           size: 18,
//                           color: controller.isInsideOffice.value
//                               ? Colors.green
//                               : Colors.red,
//                         ),
//                         const SizedBox(width: 6),
//                         Text(
//                           controller.isInsideOffice.value
//                               ? "Inside Office Area"
//                               : "Outside Office Area",
//                           style: TextStyle(
//                             color: controller.isInsideOffice.value
//                                 ? Colors.green
//                                 : Colors.red,
//                           ),
//                         ),
//                       ],
//                     ),
//
//                     // const Spacer(),
//                     SizedBox(height: 16,),
//
//                     /// CLOCK IN / CLOCK OUT BUTTON
//                     SizedBox(
//                       width: double.infinity,
//                       height: 52,
//                       child: ElevatedButton(
//                         onPressed: controller.isClockedIn.value
//                             ? controller.clockOut
//                             : controller.clockIn,
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: controller.isClockedIn.value
//                               ? Colors.red
//                               : Colors.blue,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(14),
//                           ),
//                         ),
//                         child: Text(
//                           controller.isClockedIn.value
//                               ? "Clock Out"
//                               : "Clock In",
//                           style: const TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ),
//
//                     const SizedBox(height: 14),
//                   ],
//                 );
//               }),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   /// ================= HELPERS =================
//
//   String _formattedNow() {
//     return "${_now.day} ${_month(_now.month)} ${_now.year} | ${_formatTime(_now)}";
//   }
//
//   String _formatTime(DateTime date) {
//     final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
//     final ampm = date.hour >= 12 ? "PM" : "AM";
//     return "$hour:${date.minute.toString().padLeft(2, '0')} $ampm";
//   }
//
//   String _month(int m) =>
//       const ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"][m - 1];
//
//   double _zoomForRadius(double radius) {
//     if (radius <= 200) return 17;
//     if (radius <= 500) return 16;
//     if (radius <= 1000) return 15;
//     if (radius <= 2000) return 14;
//     return 13;
//   }
//
// }



import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../AllUiControllers/attendance_controller.dart';
import '../../auth/login/LoginController.dart';

class AttendanceView extends StatefulWidget {
  const AttendanceView({super.key});

  @override
  State<AttendanceView> createState() => _AttendanceViewState();
}

class _AttendanceViewState extends State<AttendanceView> {
  final loginController = Get.put(LoginController());
  final controller = Get.put(AttendanceController());

  GoogleMapController? _map;
  bool _cameraMoved = false;

  Timer? _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();

    ever(controller.isOfficeLoaded, (_) => _moveCamera());

    _timer = Timer.periodic(
      const Duration(seconds: 1),
          (_) => setState(() => _now = DateTime.now()),
    );
  }

  void _moveCamera() {
    if (_cameraMoved) return;
    if (_map == null) return;
    if (!controller.isOfficeLoaded.value) return;

    _cameraMoved = true;

    _map!.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(controller.officeLat, controller.officeLng),
        _zoom(controller.officeRadius),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      // backgroundColor: const Color(0xFFF5F6FA), // Removed to use main theme
      body: Column(
        children: [
          SizedBox(
            height: 350,
            child: Obx(() {
              return GoogleMap(
                onMapCreated: (c) {
                  _map = c;
                  _moveCamera();
                },
                initialCameraPosition: const CameraPosition(
                  target: LatLng(31.32495, 73.42946),
                  zoom: 14,
                ),
                myLocationEnabled: true,
                circles: controller.isOfficeLoaded.value
                    ? {
                  Circle(
                    circleId: const CircleId("office"),
                    center: LatLng(
                      controller.officeLat,
                      controller.officeLng,
                    ),
                    radius: controller.officeRadius,
                    strokeWidth: 2,
                    strokeColor: Colors.blue,
                    fillColor: Colors.blue.withOpacity(0.2),
                  )
                }
                    : {},
              );
            }),
          ),

          Expanded(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF013B46) : Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                boxShadow: [
                  if (!isDark)
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.2),
                      blurRadius: 10,
                      spreadRadius: 2,
                      offset: const Offset(0, -2),
                    ),
                ],
              ),
              child: Obx(() {
                return Column(
                  children: [
                    Text(
                      controller.greeting,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                     Text(
                      loginController.name.value,
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "${_now.hour}:${_now.minute.toString().padLeft(2, '0')}",
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          controller.isInsideOffice.value
                              ? Icons.location_on
                              : Icons.location_off,
                          color: controller.isInsideOffice.value
                              ? Colors.green
                              : Colors.red,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          controller.isInsideOffice.value
                              ? "Inside Office"
                              : "Outside Office",
                          style: TextStyle(
                            color: controller.isInsideOffice.value
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: controller.isClockedIn.value
                          ? controller.clockOut
                          : controller.clockIn,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: controller.isClockedIn.value
                            ? Colors.red
                            : Colors.blue,
                        minimumSize: const Size.fromHeight(50),
                      ),
                      child: Text(
                        controller.isClockedIn.value
                            ? "Clock Out"
                            : "Clock In",
                      ),
                    )
                  ],
                );
              }),
            ),
          )
        ],
      ),
    );
  }

  double _zoom(double r) {
    if (r <= 300) return 17;
    if (r <= 800) return 15;
    if (r <= 1500) return 14;
    return 13;
  }
}