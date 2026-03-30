import 'package:flutter/foundation.dart';

import '../data/repositories/auth_repository.dart';

class AuthController extends ChangeNotifier {
  AuthController({
    AuthRepository? repository,
  }) : _repository = repository ?? AuthRepository() {
    _isSignedIn = _repository.isSignedIn;
  }

  final AuthRepository _repository;
  bool _isSignedIn = false;

  bool get isSignedIn => _isSignedIn;

  void refreshAuthState() {
    final nextValue = _repository.isSignedIn;

    if (nextValue == _isSignedIn) {
      return;
    }

    _isSignedIn = nextValue;
    notifyListeners();
  }
}
