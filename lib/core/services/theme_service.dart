import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'local_storage_service.dart';

class ThemeService {
  final _storage = Get.find<LocalStorageService>();
  final _key = 'isDarkMode';

  ThemeMode get theme => _loadThemeFromBox() ? ThemeMode.dark : ThemeMode.light;

  bool _loadThemeFromBox() => _storage.box.read(_key) ?? true;

  void _saveThemeToBox(bool isDarkMode) => _storage.box.write(_key, isDarkMode);

  void switchTheme() {
    Get.changeThemeMode(_loadThemeFromBox() ? ThemeMode.light : ThemeMode.dark);
    _saveThemeToBox(!_loadThemeFromBox());
  }

  bool get isDarkMode => _loadThemeFromBox();
}
