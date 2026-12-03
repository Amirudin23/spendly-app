import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/constants/firestore_paths.dart';

class AuthRepository {
  AuthRepository({FirebaseAuth? firebaseAuth, FirebaseFirestore? firestore})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  static Future<void>? _googleSignInInitialization;

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  Future<UserCredential?> signInWithGoogle() async {
    await _initializeGoogleSignIn();

    late final GoogleSignInAccount googleUser;
    try {
      googleUser = await _googleSignIn.authenticate();
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }

    final idToken = googleUser.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw StateError('Google Sign-In tidak mengembalikan ID token.');
    }

    final credential = GoogleAuthProvider.credential(idToken: idToken);
    final userCredential = await _firebaseAuth.signInWithCredential(credential);
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw StateError('Firebase tidak mengembalikan data akun pengguna.');
    }

    try {
      await _createUserDocumentIfMissing(user);
    } catch (error, stackTrace) {
      try {
        await _firebaseAuth.signOut();
      } catch (_) {
        // Preserve the profile initialization error for the provider to report.
      }
      Error.throwWithStackTrace(error, stackTrace);
    }

    return userCredential;
  }

  Future<void> signOut() async {
    await _initializeGoogleSignIn();
    await Future.wait([_firebaseAuth.signOut(), _googleSignIn.signOut()]);
  }

  Future<void> _initializeGoogleSignIn() {
    return _googleSignInInitialization ??= _googleSignIn.initialize();
  }

  Future<void> _createUserDocumentIfMissing(User user) async {
    final document = _firestore
        .collection(FirestorePaths.usersCollection)
        .doc(user.uid);

    await _firestore.runTransaction<void>((transaction) async {
      final snapshot = await transaction.get(document);
      if (snapshot.exists) return;

      transaction.set(document, {
        FirestoreFields.displayName: user.displayName ?? '',
        FirestoreFields.email: user.email ?? '',
        FirestoreFields.photoUrl: user.photoURL,
        FirestoreFields.photoBase64: null,
        FirestoreFields.createdAt: FieldValue.serverTimestamp(),
        FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
      });
    });
  }
}
