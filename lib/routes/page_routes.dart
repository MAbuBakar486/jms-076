import 'package:get/get.dart';
import '../bindings/attendance_binding.dart';
import '../bindings/editprofile_binding.dart';
import '../bindings/login_binding.dart';
import '../bindings/notification_binding.dart';
import '../bindings/resetPasswordBinding.dart';
import '../core/services/Editprofile.dart';
import '../core/services/Notification.dart';
import '../features/StarterScreens/onboarding/onboarding_view.dart';
import '../features/dashboard/Home/AllLectures/AllLectures.dart';
import '../features/dashboard/attendance/attendance.dart';
import '../features/auth/resetpassword/resetPassword.dart';
import '../features/dashboard/Home/homeview.dart';
import '../features/dashboard/Studentview/studentdetail.dart';
import '../features/dashboard/Studentview/students.dart';
import '../features/dashboard/Setting/profile.dart';
import '../features/StarterScreens/splash/splash_view.dart';
import '../bindings/splash_binding.dart';
import '../features/auth/login/login_view.dart';
import '../features/dashboard/dashboard_view.dart';
import '../bindings/dashboard_binding.dart';
import '../features/dashboard/teacherleave/LeaveApplication.dart';
import '../features/dashboard/teacherleave/MyLeave.dart';
import '../features/dashboard/teacherleave/teacher.dart';
import '../features/dashboard/teacherleave/studentattendance.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [

    ///Starting screens
    GetPage(
      name: Routes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: Routes.onboarding,
      page: () => const OnboardingScreen(),
    ),
    GetPage(
      name: Routes.dashboard,
      page: () => const DashboardView(),
      binding: DashboardBinding(),
    ),


    ///Auth
    GetPage(
      name: Routes.login,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: Routes.editProfile,
      page: () => const EditProfileView(),
      binding: EditProfileBinding(),
    ),
    GetPage(
      name: Routes.resetProfile,
      page: () => const ResetPasswordView(),
      binding: ResetPasswordBinding(),
    ),


    ///Navbar links
    GetPage(
      name: Routes.home,
      page: () => const HomeView(),
    ),
    GetPage(
      name: Routes.profile,
      page: () => const ProfileSettingsView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: Routes.attendance,
      page: () => AttendanceView(),
      binding: AttendanceBinding(),
    ),
    GetPage(
      name: Routes.studentDetails,
      page: () => StudentProfileView(),
    ),
    GetPage(
      name: Routes.allStudents,
      page: () => StudentsView(),
      binding: DashboardBinding(),
    ),
    GetPage(
      name: Routes.teacherLeave,
      page: () => MyLeavesScreen(),
    ),
    GetPage(
      name: Routes.studentAttendanceView,
      page: () => StudentAttendanceView(),
    ),
    GetPage(
      name: Routes.teacher,
      page: () => TeacherDashboardView(),
    ),

    ///Others
    GetPage(
      name: Routes.notification,
      page: () => const NotificationView(),
      binding: NotificationBinding(),
    ),
    GetPage(
      name: Routes.applyForLeave,
      page: () => LeaveApplicationScreen(),
    ),
    GetPage(
      name: Routes.allLectures,
      page: () => AlllecturesStats(),
    ),


  ];
}
