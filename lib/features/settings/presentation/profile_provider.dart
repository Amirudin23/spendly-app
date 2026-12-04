import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../data/profile_repository.dart';
import '../data/user_profile.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileProvider({required User user, ProfileRepository? repository})
    : _fallback = UserProfile.fromUser(user),
      _repository = repository ?? ProfileRepository(uid: user.uid) {
    _profile = _fallback;
    _subscription = _repository.watchProfile(fallback: _fallback).listen(
      (profile) {
        if (_isDisposed) return;
        _profile = profile;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (Object error) {
        if (_isDisposed) return;
        _isLoading = false;
        _errorMessage = 'Profil tidak dapat dimuat. Silakan coba lagi.';
        notifyListeners();
      },
    );
  }

  final UserProfile _fallback;
  final ProfileRepository _repository;
  late final StreamSubscription<UserProfile> _subscription;
  late UserProfile _profile;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isDisposed = false;
  String? _errorMessage;

  UserProfile get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  Future<bool> updateDisplayName(String displayName) async {
    if (_isSaving) return false;
    final value = displayName.trim();
    if (value.isEmpty) {
      _errorMessage = 'Nama tidak boleh kosong.';
      _notifyListeners();
      return false;
    }

    return _save(() => _repository.updateDisplayName(value));
  }

  Future<bool> updatePhotoBase64(String photoBase64) {
    if (_isSaving) return Future.value(false);
    return _save(() => _repository.updatePhotoBase64(photoBase64));
  }

  Future<bool> _save(Future<void> Function() operation) async {
    _isSaving = true;
    _errorMessage = null;
    _notifyListeners();

    try {
      await operation();
      return true;
    } catch (_) {
      _errorMessage = 'Perubahan profil tidak dapat disimpan. Silakan coba lagi.';
      return false;
    } finally {
      _isSaving = false;
      _notifyListeners();
    }
  }

  void _notifyListeners() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
