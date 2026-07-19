import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:medicine_reminder/core/services/firestore_service.dart';
import 'package:medicine_reminder/core/services/logger_service.dart';
import '../models/compliance_model.dart';

class ComplianceRemoteDataSource {
  final FirestoreService _firestoreService;
  final LoggerService _logger;

  ComplianceRemoteDataSource(this._firestoreService, this._logger);

  String _collectionPath(String userId) => 'users/$userId/compliance';

  Future<ComplianceModel> recordDoseTaken(
    String userId,
    ComplianceModel model,
  ) async {
    final data = model.toFirestoreJson();
    final docId = await _firestoreService.addDocument(
      collection: _collectionPath(userId),
      data: data,
    );

    final finalModel = ComplianceModel(
      id: docId,
      medicineId: model.medicineId,
      medicineName: model.medicineName,
      scheduledHour: model.scheduledHour,
      scheduledMinute: model.scheduledMinute,
      takenAt: model.takenAt,
      status: model.status,
      date: model.date,
    );

    _logger.info('Dose recorded: $docId');
    return finalModel;
  }

  Future<List<ComplianceModel>> getComplianceByDate(
    String userId,
    DateTime date,
  ) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final data = await _firestoreService.getCollection(
      collection: _collectionPath(userId),
      queryBuilder: (query) => query
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('date', isLessThan: Timestamp.fromDate(endOfDay))
          .orderBy('date', descending: false),
    );

    return data.map((json) => ComplianceModel.fromJson(json)).toList();
  }
}
