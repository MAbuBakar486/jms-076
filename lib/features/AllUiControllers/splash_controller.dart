import 'package:get/get.dart';
import '../../routes/app_routes.dart';
import '../../core/services/local_storage_service.dart';

class SplashController extends GetxController {

  var visible = true.obs;
  final LocalStorageService storage =
  Get.find<LocalStorageService>();

  @override
  void onInit() {
    super.onInit();
    _startFade();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(seconds: 3));

    if (storage.isFirstTime()) {
      Get.offAllNamed(Routes.onboarding);
      return;
    }

    if (storage.isLoggedIn()) {
      Get.offAllNamed(Routes.dashboard);
    } else {
      Get.offAllNamed(Routes.login);
    }
  }

  void _startFade() async {
    while (true) {
      await Future.delayed(const Duration(milliseconds: 800));
      visible.toggle();
    }
  }
}

