import 'package:firebase_core/firebase_core.dart';

import 'logger_service.dart';

class FirebaseService {
  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
      LoggerService().info('Firebase initialized successfully');
    } catch (e) {
      LoggerService().error('Firebase initialization failed: $e');
    }
  }
}
