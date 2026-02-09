// lib/bindings/attendance_binding.dart
import 'package:get/get.dart';
import '../features/AllUiControllers/attendance_controller.dart';

class AttendanceBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(AttendanceController());
  }
}
