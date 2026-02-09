import 'package:get/get.dart';
import '../features/AllUiControllers/ResetPassword.dart';

class ResetPasswordBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(ResetPasswordController());
  }
}
