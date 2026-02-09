import 'package:get_storage/get_storage.dart';

class LocalStorageService {
  static const String _firstTimeKey = 'is_first_time';
  static const String _loggedInKey = 'is_logged_in';

  final GetStorage _box = GetStorage();

  static Future<void> init() async {
    await GetStorage.init();
  }

  // ---------- First Time ----------
  bool isFirstTime() {
    return _box.read(_firstTimeKey) ?? true;
  }

  void setNotFirstTime() {
    _box.write(_firstTimeKey, false);
  }

  // ---------- Login State ----------
  bool isLoggedIn() {
    return _box.read(_loggedInKey) ?? false;
  }

  void setLoggedIn(bool value) {
    _box.write(_loggedInKey, value);
  }

  void logout() {
    // _box.remove(_loggedInKey);
    _box.write(_loggedInKey, false);
    // _box.write(_loggedInKey, false);
  }

  GetStorage get box => _box;
}
