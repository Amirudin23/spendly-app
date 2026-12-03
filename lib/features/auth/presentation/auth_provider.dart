import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../data/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthRepository? repository})
    : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;
  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Stream<User?> get authStateChanges => _repository.authStateChanges;

  Future<bool> signIn() async {
    if (_isLoading) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _repository.signInWithGoogle() != null;
    } on FirebaseException catch (error) {
      _errorMessage = _firebaseErrorMessage(error);
      return false;
    } on GoogleSignInException catch (error) {
      _errorMessage = _googleSignInErrorMessage(error);
      return false;
    } catch (_) {
      _errorMessage = 'Gagal masuk dengan Google. Silakan coba lagi.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.signOut();
    } on FirebaseException catch (error) {
      _errorMessage = _firebaseErrorMessage(error);
    } on GoogleSignInException catch (error) {
      _errorMessage = _googleSignInErrorMessage(error);
    } catch (_) {
      _errorMessage = 'Gagal keluar dari akun. Silakan coba lagi.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  String _firebaseErrorMessage(FirebaseException error) {
    return switch (error.code) {
      'network-request-failed' =>
        'Tidak ada koneksi internet. Periksa koneksi lalu coba lagi.',
      'unavailable' || 'deadline-exceeded' =>
        'Layanan Firebase tidak merespons. Periksa koneksi lalu coba lagi.',
      'permission-denied' => 'Akses Firestore ditolak. Periksa aturan keamanan Firestore untuk profil pengguna.',
      'failed-precondition' =>
        'Firestore belum siap. Periksa konfigurasi database lalu coba lagi.',
      'too-many-requests' =>
        'Terlalu banyak percobaan. Coba lagi beberapa saat nanti.',
      _ => 'Terjadi masalah saat mengakses akun. Silakan coba lagi.',
    };
  }

  String _googleSignInErrorMessage(GoogleSignInException error) {
    return switch (error.code) {
      GoogleSignInExceptionCode.clientConfigurationError ||
      GoogleSignInExceptionCode.providerConfigurationError => 'Konfigurasi Google Sign-In belum sesuai. Periksa konfigurasi OAuth dan Firebase.',
      GoogleSignInExceptionCode.uiUnavailable =>
        'Layar Google Sign-In tidak tersedia. Tutup aplikasi lalu coba lagi.',
      GoogleSignInExceptionCode.interrupted =>
        'Proses Google Sign-In terhenti. Silakan coba lagi.',
      _ => 'Gagal masuk dengan Google. Silakan coba lagi.',
    };
  }
}
