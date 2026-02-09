import 'package:get/get.dart';
import '../core/services/Notification.dart';

class NotificationBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(NotificationController());
  }
}
