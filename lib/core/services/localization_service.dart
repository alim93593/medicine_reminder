import 'package:easy_localization/easy_localization.dart';

class LocalizationService {
  Future<void> init() => EasyLocalization.ensureInitialized();
}
