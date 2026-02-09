import 'package:get/get.dart';
import '../features/auth/login/LoginController.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<LoginController>(LoginController());
  }
}
