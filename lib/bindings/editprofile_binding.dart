import 'package:get/get.dart';
import '../features/AllUiControllers/editProfileController.dart';

class EditProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(EditProfileController());
  }
}
