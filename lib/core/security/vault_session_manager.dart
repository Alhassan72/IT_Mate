import 'dart:async';
import 'package:flutter/foundation.dart';
import '../constants/app_constants.dart';
import 'vault_crypto_service.dart';

class VaultSessionManager extends ChangeNotifier {
  VaultSessionManager(this._crypto);

  final VaultCryptoService _crypto;
  Timer? _timer;
  int _autoLockMinutes = AppConstants.defaultAutoLockMinutes;

  int get autoLockMinutes => _autoLockMinutes;
  bool get isUnlocked => _crypto.isUnlocked;

  void updateTimeout(int minutes) {
    _autoLockMinutes = minutes;
    if (_crypto.isUnlocked) _restartTimer();
    notifyListeners();
  }

  void markActivity() {
    if (_crypto.isUnlocked && _autoLockMinutes > 0) {
      _restartTimer();
    }
  }

  void onUnlocked() {
    _restartTimer();
    notifyListeners();
  }

  void lock() {
    _timer?.cancel();
    _timer = null;
    _crypto.lock();
    notifyListeners();
  }

  void _restartTimer() {
    _timer?.cancel();
    if (_autoLockMinutes <= 0) return;
    _timer = Timer(Duration(minutes: _autoLockMinutes), lock);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
