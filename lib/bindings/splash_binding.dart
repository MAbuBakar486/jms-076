import 'package:get/get.dart';
import '../core/services/local_storage_service.dart';
import '../features/AllUiControllers/splash_controller.dart';

class SplashBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<LocalStorageService>(LocalStorageService());
    Get.put<SplashController>(SplashController());
  }
}
