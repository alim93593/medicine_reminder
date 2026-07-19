import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:medicine_reminder/core/services/firestore_service.dart';
import 'package:medicine_reminder/core/services/logger_service.dart';
import '../models/pharmacy_model.dart';

class PharmacyRemoteDataSource {
  final FirestoreService _firestoreService;
  final LoggerService _logger;

  PharmacyRemoteDataSource(this._firestoreService, this._logger);

  String _collectionPath(String userId) => 'users/$userId/pharmacies';

  Future<List<PharmacyModel>> getPharmacies(String userId) async {
    final data = await _firestoreService.getCollection(
      collection: _collectionPath(userId),
      queryBuilder: (query) => query.orderBy('createdAt', descending: true),
    );

    return data.map((json) => PharmacyModel.fromJson(json)).toList();
  }

  Stream<List<PharmacyModel>> streamPharmacies(String userId) {
    return _firestoreService
        .streamCollection(
          collection: _collectionPath(userId),
          queryBuilder: (query) => query.orderBy('createdAt', descending: true),
        )
        .map(
          (data) => data.map((json) => PharmacyModel.fromJson(json)).toList(),
        );
  }

  Future<PharmacyModel> addPharmacy(
    String userId,
    PharmacyModel pharmacy,
  ) async {
    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('pharmacies')
        .doc();

    final model = PharmacyModel(
      id: docRef.id,
      name: pharmacy.name,
      address: pharmacy.address,
      phone: pharmacy.phone,
      createdAt: pharmacy.createdAt,
      updatedAt: pharmacy.updatedAt,
    );

    await _firestoreService.setDocument(
      collection: _collectionPath(userId),
      documentId: docRef.id,
      data: model.toFirestoreJson(),
    );
    _logger.info('Pharmacy added: ${docRef.id}');
    return model;
  }

  Future<PharmacyModel> updatePharmacy(
    String userId,
    PharmacyModel pharmacy,
  ) async {
    await _firestoreService.updateDocument(
      collection: _collectionPath(userId),
      documentId: pharmacy.id,
      data: pharmacy.toFirestoreJson(),
    );

    _logger.info('Pharmacy updated: ${pharmacy.id}');
    return pharmacy;
  }

  Future<void> deletePharmacy(String userId, String pharmacyId) async {
    await _firestoreService.deleteDocument(
      collection: _collectionPath(userId),
      documentId: pharmacyId,
    );

    _logger.info('Pharmacy deleted: $pharmacyId');
  }
}
