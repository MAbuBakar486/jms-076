import 'package:get/get.dart';
import '../features/AllUiControllers/dashboard_controller.dart';
import '../features/AllUiControllers/studentsController.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(DashboardController());
    Get.put(StudentsController(), permanent: true);
  }
}

