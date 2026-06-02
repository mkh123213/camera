import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:corereusablepackage/corereusablepackage.dart';

import '../../../../core/constants/firestore_collections.dart';
import '../models/status_update_model.dart';

class StatusUpdateRemoteDataSource {
  final FirestoreService _firestore;

  StatusUpdateRemoteDataSource(this._firestore);

  Future<List<StatusUpdateModel>> getAll({int limit = 200}) async {
    final snap = await _firestore.getCollection(
      FirestoreCollections.statusUpdates,
      queryBuilder: (ref) => ref.orderBy('created_date', descending: true),
      limit: limit,
    );
    return snap.docs.map(StatusUpdateModel.fromFirestore).toList();
  }

  Future<List<StatusUpdateModel>> getByApartmentId(
    String apartmentId, {
    String? approvalStatus,
  }) async {
    final snap = await _firestore.getCollection(
      FirestoreCollections.statusUpdates,
      queryBuilder: (ref) {
        Query<Map<String, dynamic>> q =
            ref.where('apartment_id', isEqualTo: apartmentId);
        if (approvalStatus != null) {
          q = q.where('approval_status', isEqualTo: approvalStatus);
        }
        return q.orderBy('created_date', descending: true);
      },
    );
    return snap.docs.map(StatusUpdateModel.fromFirestore).toList();
  }

  Future<List<StatusUpdateModel>> getRecent({int limit = 10}) async {
    final snap = await _firestore.getCollection(
      FirestoreCollections.statusUpdates,
      queryBuilder: (ref) => ref.orderBy('created_date', descending: true),
      limit: limit,
    );
    return snap.docs.map(StatusUpdateModel.fromFirestore).toList();
  }

  Future<String> create(StatusUpdateModel update) async {
    final doc = await _firestore.addDoc(FirestoreCollections.statusUpdates, {
      ...update.toJson(),
      'created_date': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  Future<void> update(String id, Map<String, dynamic> data) =>
      _firestore.updateDoc('${FirestoreCollections.statusUpdates}/$id', data);
}
