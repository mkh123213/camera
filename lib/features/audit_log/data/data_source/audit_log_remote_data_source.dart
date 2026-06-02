import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:corereusablepackage/corereusablepackage.dart';

import '../../../../core/constants/firestore_collections.dart';
import '../models/audit_log_model.dart';

class AuditLogRemoteDataSource {
  final FirestoreService _firestore;

  AuditLogRemoteDataSource(this._firestore);

  Future<List<AuditLogModel>> getAll({int limit = 200}) async {
    final snap = await _firestore.getCollection(
      FirestoreCollections.auditLogs,
      queryBuilder: (ref) => ref.orderBy('created_date', descending: true),
      limit: limit,
    );
    return snap.docs.map(AuditLogModel.fromFirestore).toList();
  }

  Future<void> create(AuditLogModel log) async {
    await _firestore.addDoc(FirestoreCollections.auditLogs, {
      ...log.toJson(),
      'created_date': FieldValue.serverTimestamp(),
    });
  }
}
