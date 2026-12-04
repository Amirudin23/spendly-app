import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import 'package:firebase_auth/firebase_auth.dart' show User;

import '../../../core/constants/firestore_paths.dart';

class UserProfile {
  const UserProfile({
    required this.displayName,
    required this.email,
    required this.photoUrl,
    required this.photoBase64,
  });

  final String displayName;
  final String email;
  final String? photoUrl;
  final String? photoBase64;

  factory UserProfile.fromUser(User user) {
    return UserProfile(
      displayName: user.displayName ?? '',
      email: user.email ?? '',
      photoUrl: user.photoURL,
      photoBase64: null,
    );
  }

  factory UserProfile.fromFirestore(
    firestore.DocumentSnapshot<Map<String, dynamic>> snapshot, {
    required UserProfile fallback,
  }) {
    final data = snapshot.data();
    if (data == null) return fallback;

    return UserProfile(
      displayName: data[FirestoreFields.displayName] as String? ??
          fallback.displayName,
      email: data[FirestoreFields.email] as String? ?? fallback.email,
      photoUrl: data[FirestoreFields.photoUrl] as String? ?? fallback.photoUrl,
      photoBase64:
          data[FirestoreFields.photoBase64] as String? ?? fallback.photoBase64,
    );
  }
}
