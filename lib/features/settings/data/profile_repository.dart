import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/constants/firestore_paths.dart';
import 'user_profile.dart';

class ProfileRepository {
  ProfileRepository({required String uid, FirebaseFirestore? firestore})
    : _document = (firestore ?? FirebaseFirestore.instance)
          .collection(FirestorePaths.usersCollection)
          .doc(uid);

  final DocumentReference<Map<String, dynamic>> _document;

  Stream<UserProfile> watchProfile({required UserProfile fallback}) {
    return _document.snapshots().map(
      (snapshot) => UserProfile.fromFirestore(snapshot, fallback: fallback),
    );
  }

  Future<void> updateDisplayName(String displayName) {
    return _document.update({
      FirestoreFields.displayName: displayName,
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    });
  }

  Future<void> updatePhotoBase64(String photoBase64) {
    return _document.update({
      FirestoreFields.photoBase64: photoBase64,
      FirestoreFields.updatedAt: FieldValue.serverTimestamp(),
    });
  }
}
