import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:corereusablepackage/corereusablepackage.dart';

import '../../../../core/constants/firestore_collections.dart';
import '../models/camera_model.dart';

class CameraRemoteDataSource {
  final FirestoreService _firestore;

  CameraRemoteDataSource(this._firestore);

  Future<List<CameraModel>> getAll() async {
    final snap = await _firestore.getCollection(
      FirestoreCollections.cameras,
      queryBuilder: (ref) => ref.orderBy('created_date', descending: true),
    );
    return snap.docs.map(CameraModel.fromFirestore).toList();
  }

  Future<String> create(CameraModel camera) async {
    final doc = await _firestore.addDoc(FirestoreCollections.cameras, {
      ...camera.toJson(),
      'created_date': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  Future<void> update(String id, Map<String, dynamic> data) =>
      _firestore.updateDoc('${FirestoreCollections.cameras}/$id', data);

  Future<void> delete(String id) =>
      _firestore.deleteDoc('${FirestoreCollections.cameras}/$id');
}
