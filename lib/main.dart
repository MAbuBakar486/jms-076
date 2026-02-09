import 'package:get/get.dart';
import 'firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:saifiapp/routes/app_routes.dart';
import 'package:saifiapp/routes/page_routes.dart';
import 'core/services/local_storage_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:saifiapp/core/utils/app_colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:saifiapp/core/services/theme_service.dart';


/// Platform  Firebase App Id
// web       1:357806761282:web:a5ae68473fd52d05ec94db
// android   1:357806761282:android:371cc01fb7989798ec94db
// ios       1:357806761282:ios:d1b7193dfb4ba9ceec94db
// macos     1:357806761282:ios:11ac96d134d6b1a7ec94db
// windows   1:357806761282:web:c0e72d6af9f9e6fbec94db
//Get.find<DashboardController>().changeTabIndex(0);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalStorageService.init();
  Get.put(LocalStorageService(), permanent: true);
  Get.put(ThemeService(), permanent: true);
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  FirebaseFirestore.instance.settings =
  const Settings(persistenceEnabled: true);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      initialBinding: InitialBinding(),
      theme: AppThemes.light,
      darkTheme: AppThemes.dark,
      themeMode: Get.find<ThemeService>().theme,
      initialRoute: Routes.splash,
      getPages: AppPages.pages,
    );
  }
}


class InitialBinding extends Bindings {
  @override
  void dependencies() {
  }
}

