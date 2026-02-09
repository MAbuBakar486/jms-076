import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';

class DashboardController extends GetxController {
  var tabIndex = 2.obs;
  var isNavbarVisible = true.obs;


  void changeTabIndex(int index) {
    tabIndex.value = index;
  }
  void updateNavbarVisibility(UserScrollNotification notification) {
    if (notification.direction == ScrollDirection.reverse &&
        isNavbarVisible.value) {
      isNavbarVisible.value = false;
    } else if (notification.direction == ScrollDirection.forward &&
        !isNavbarVisible.value) {
      isNavbarVisible.value = true;
    }
  }
}
