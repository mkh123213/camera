import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:corereusablepackage/corereusablepackage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user_model.dart';
import '../../../../core/constants/firestore_collections.dart';

class AuthRemoteDataSource {
  final FirebaseAuthService _authService;
  final FirestoreService _firestoreService;
  final GoogleSignIn _googleSignIn;

  AuthRemoteDataSource(this._authService, this._firestoreService)
      : _googleSignIn = GoogleSignIn();

  User? get firebaseUser => _authService.currentUser;
  bool get isLoggedIn => _authService.isLoggedIn;

  Future<AppUserModel> signInWithEmail(String email, String password) async {
    await _authService.signInWithEmail(email: email, password: password);
    return _getOrCreateUserDoc();
  }

  Future<AppUserModel> registerWithEmail(
    String email,
    String password,
    String? fullName,
  ) async {
    await _authService.registerWithEmail(email: email, password: password);
    if (fullName != null) await _authService.updateDisplayName(fullName);
    return _createUserDoc(fullName: fullName);
  }

  Future<AppUserModel> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) throw Exception('google_sign_in_cancelled');
    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );
    await FirebaseAuth.instance.signInWithCredential(credential);
    return _getOrCreateUserDoc();
  }

  Future<void> sendPasswordReset(String email) =>
      _authService.sendPasswordReset(email);

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _authService.signOut();
  }

  Future<AppUserModel> getCurrentUser() async => _getOrCreateUserDoc();

  Future<AppUserModel> _getOrCreateUserDoc({String? fullName}) async {
    final user = _authService.currentUser!;
    final doc = await _firestoreService
        .getDoc('${FirestoreCollections.users}/${user.uid}');
    if (doc.exists) return AppUserModel.fromFirestore(doc);
    return _createUserDoc(fullName: fullName);
  }

  Future<AppUserModel> _createUserDoc({String? fullName}) async {
    final user = _authService.currentUser!;
    final model = AppUserModel(
      id: user.uid,
      email: user.email ?? '',
      fullName: fullName ?? user.displayName,
      role: 'admin',
      photoUrl: user.photoURL,
    );
    await _firestoreService.setDoc(
      '${FirestoreCollections.users}/${user.uid}',
      {...model.toJson(), 'created_date': FieldValue.serverTimestamp()},
    );
    return model;
  }
}
