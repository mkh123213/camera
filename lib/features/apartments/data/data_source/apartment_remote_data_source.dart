import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:corereusablepackage/corereusablepackage.dart';

import '../../../../core/constants/firestore_collections.dart';
import '../models/apartment_model.dart';

class ApartmentRemoteDataSource {
  final FirestoreService _firestore;

  ApartmentRemoteDataSource(this._firestore);

  Future<List<ApartmentModel>> getAll() async {
    final snap = await _firestore.getCollection(
      FirestoreCollections.apartments,
      queryBuilder: (ref) => ref.orderBy('created_date', descending: true),
    );
    return snap.docs.map(ApartmentModel.fromFirestore).toList();
  }

  Future<List<ApartmentModel>> getByProjectId(String projectId) async {
    final snap = await _firestore.getCollection(
      FirestoreCollections.apartments,
      queryBuilder: (ref) => ref.where('project_id', isEqualTo: projectId),
    );
    return snap.docs.map(ApartmentModel.fromFirestore).toList();
  }

  Future<List<ApartmentModel>> getByOwnerEmail(String email) async {
    final snap = await _firestore.getCollection(
      FirestoreCollections.apartments,
      queryBuilder: (ref) => ref.where('owner_email', isEqualTo: email),
    );
    return snap.docs.map(ApartmentModel.fromFirestore).toList();
  }

  Future<ApartmentModel?> getById(String id) async {
    final doc =
        await _firestore.getDoc('${FirestoreCollections.apartments}/$id');
    if (!doc.exists) return null;
    return ApartmentModel.fromFirestore(doc);
  }

  Future<String> create(ApartmentModel apartment) async {
    final doc = await _firestore.addDoc(FirestoreCollections.apartments, {
      ...apartment.toJson(),
      'created_date': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  Future<void> update(String id, Map<String, dynamic> data) =>
      _firestore.updateDoc('${FirestoreCollections.apartments}/$id', data);

  Future<void> delete(String id) =>
      _firestore.deleteDoc('${FirestoreCollections.apartments}/$id');
}
