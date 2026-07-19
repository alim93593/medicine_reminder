import 'package:medicine_reminder/core/services/local_storage.dart';

class AuthLocalDataSource {
  static const _kLoggedInKey = 'is_logged_in';

  final LocalStorageService _storage;

  AuthLocalDataSource(this._storage);

  Future<void> setLoggedIn(bool value) async {
    await _storage.setBool(_kLoggedInKey, value);
  }

  bool get isLoggedIn {
    return _storage.getBool(_kLoggedInKey) ?? false;
  }

  Future<void> clear() async {
    await _storage.remove(_kLoggedInKey);
  }
}
