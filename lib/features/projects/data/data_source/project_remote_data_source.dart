import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:corereusablepackage/corereusablepackage.dart';

import '../../../../core/constants/firestore_collections.dart';
import '../models/project_model.dart';

class ProjectRemoteDataSource {
  final FirestoreService _firestore;

  ProjectRemoteDataSource(this._firestore);

  Future<List<ProjectModel>> getAll() async {
    final snap = await _firestore.getCollection(
      FirestoreCollections.projects,
      queryBuilder: (ref) => ref.orderBy('created_date', descending: true),
    );
    return snap.docs.map(ProjectModel.fromFirestore).toList();
  }

  Future<ProjectModel?> getById(String id) async {
    final doc =
        await _firestore.getDoc('${FirestoreCollections.projects}/$id');
    if (!doc.exists) return null;
    return ProjectModel.fromFirestore(doc);
  }

  Future<String> create(ProjectModel project) async {
    final doc = await _firestore.addDoc(FirestoreCollections.projects, {
      ...project.toJson(),
      'created_date': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  Future<void> update(String id, Map<String, dynamic> data) =>
      _firestore.updateDoc('${FirestoreCollections.projects}/$id', data);

  Future<void> delete(String id) =>
      _firestore.deleteDoc('${FirestoreCollections.projects}/$id');
}
