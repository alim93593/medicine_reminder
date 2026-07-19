import 'dart:convert';
import 'package:medicine_reminder/core/services/local_storage.dart';

class MedicineLocalDataSource {
  static const _kCachedMedicines = 'cached_medicines';

  final LocalStorageService _storage;

  MedicineLocalDataSource(this._storage);

  Future<void> cacheMedicines(List<Map<String, dynamic>> medicines) async {
    await _storage.setString(
      _kCachedMedicines,
      jsonEncode(medicines),
    );
  }

  List<Map<String, dynamic>>? getCachedMedicines() {
    final data = _storage.getString(_kCachedMedicines);
    if (data == null) return null;
    return (jsonDecode(data) as List<dynamic>)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<void> clear() async {
    await _storage.remove(_kCachedMedicines);
  }
}
