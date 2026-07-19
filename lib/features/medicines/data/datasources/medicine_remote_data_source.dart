import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:medicine_reminder/core/services/firestore_service.dart';
import 'package:medicine_reminder/core/services/logger_service.dart';
import '../models/medicine_model.dart';

class MedicineRemoteDataSource {
  final FirestoreService _firestoreService;
  final LoggerService _logger;

  MedicineRemoteDataSource(this._firestoreService, this._logger);

  String _collectionPath(String userId) => 'users/$userId/medicines';

  Future<List<MedicineModel>> getMedicines(String userId) async {
    final data = await _firestoreService.getCollection(
      collection: _collectionPath(userId),
      queryBuilder: (query) => query.orderBy('createdAt', descending: true),
    );

    return data.map((json) => MedicineModel.fromJson(json)).toList();
  }

  Stream<List<MedicineModel>> streamMedicines(String userId) {
    return _firestoreService
        .streamCollection(
          collection: _collectionPath(userId),
          queryBuilder: (query) => query.orderBy('createdAt', descending: true),
        )
        .map(
          (data) => data.map((json) => MedicineModel.fromJson(json)).toList(),
        );
  }

  Future<MedicineModel> addMedicine(String userId, MedicineModel medicine) async {
    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('medicines')
        .doc();

    final model = MedicineModel(
      id: docRef.id,
      name: medicine.name,
      dosage: medicine.dosage,
      dosageUnit: medicine.dosageUnit,
      frequency: medicine.frequency,
      reminderTimes: medicine.reminderTimes,
      notes: medicine.notes,
      isActive: medicine.isActive,
      createdAt: medicine.createdAt,
      updatedAt: medicine.updatedAt,
    );

    await _firestoreService.setDocument(
      collection: _collectionPath(userId),
      documentId: docRef.id,
      data: model.toFirestoreJson(),
    );
    _logger.info('Medicine added: ${docRef.id}');
    return model;
  }

  Future<MedicineModel> updateMedicine(String userId, MedicineModel medicine) async {
    await _firestoreService.updateDocument(
      collection: _collectionPath(userId),
      documentId: medicine.id,
      data: medicine.toFirestoreJson(),
    );

    _logger.info('Medicine updated: ${medicine.id}');
    return medicine;
  }

  Future<void> deleteMedicine(String userId, String medicineId) async {
    await _firestoreService.deleteDocument(
      collection: _collectionPath(userId),
      documentId: medicineId,
    );

    _logger.info('Medicine deleted: $medicineId');
  }

  Future<void> toggleMedicineActive(
    String userId,
    String medicineId,
    bool isActive,
  ) async {
    await _firestoreService.updateDocument(
      collection: _collectionPath(userId),
      documentId: medicineId,
      data: {
        'isActive': isActive,
        'updatedAt': Timestamp.now(),
      },
    );

    _logger.info('Medicine toggled: $medicineId -> $isActive');
  }
}
