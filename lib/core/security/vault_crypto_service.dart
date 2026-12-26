import 'dart:convert';
import 'dart:math';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';
import '../errors/exceptions.dart';

class EncryptedPayload {
  const EncryptedPayload({required this.cipherBase64, required this.ivBase64});
  final String cipherBase64;
  final String ivBase64;
}

class VaultCryptoService {
  VaultCryptoService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  final _aesGcm = AesGcm.with256bits();
  final _pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 60000,
    bits: 256,
  );

  SecretKey? _sessionDek;
  bool get isUnlocked => _sessionDek != null;

  Future<bool> hasMasterPassword() async {
    final hash = await _storage.read(key: AppConstants.secureMasterHashKey);
    return hash != null && hash.isNotEmpty;
  }

  Future<void> setupMasterPassword(String password) async {
    final salt = _randomBytes(16);
    final masterKey = await _deriveKey(password, salt);
    final masterBytes = await masterKey.extractBytes();
    final dek = await _aesGcm.newSecretKey();
    final dekBytes = await dek.extractBytes();
    final nonce = _randomBytes(12);
    final box = await _aesGcm.encrypt(dekBytes, secretKey: masterKey, nonce: nonce);

    await _storage.write(
      key: AppConstants.secureMasterHashKey,
      value: base64Encode(masterBytes),
    );
    await _storage.write(
      key: AppConstants.secureMasterSaltKey,
      value: base64Encode(salt),
    );
    await _storage.write(
      key: AppConstants.secureWrappedDekKey,
      value: base64Encode(box.cipherText),
    );
    await _storage.write(
      key: AppConstants.secureDekNonceKey,
      value: base64Encode(nonce),
    );
    await _storage.write(
      key: AppConstants.secureDekMacKey,
      value: base64Encode(box.mac.bytes),
    );
    _sessionDek = dek;
  }

  Future<bool> unlock(String password) async {
    final saltB64 = await _storage.read(key: AppConstants.secureMasterSaltKey);
    final hashB64 = await _storage.read(key: AppConstants.secureMasterHashKey);
    if (saltB64 == null || hashB64 == null) return false;

    final masterKey = await _deriveKey(password, base64Decode(saltB64));
    final derived = base64Encode(await masterKey.extractBytes());
    if (derived != hashB64) return false;

    final wrappedB64 = await _storage.read(key: AppConstants.secureWrappedDekKey);
    final nonceB64 = await _storage.read(key: AppConstants.secureDekNonceKey);
    final macB64 = await _storage.read(key: AppConstants.secureDekMacKey);
    if (wrappedB64 == null || nonceB64 == null || macB64 == null) return false;

    final dekBytes = await _aesGcm.decrypt(
      SecretBox(
        base64Decode(wrappedB64),
        nonce: base64Decode(nonceB64),
        mac: Mac(base64Decode(macB64)),
      ),
      secretKey: masterKey,
    );
    _sessionDek = SecretKey(dekBytes);
    return true;
  }

  Future<bool> changeMasterPassword(String oldPassword, String newPassword) async {
    final ok = await unlock(oldPassword);
    if (!ok || _sessionDek == null) return false;

    final dekBytes = await _sessionDek!.extractBytes();
    final salt = _randomBytes(16);
    final newMaster = await _deriveKey(newPassword, salt);
    final nonce = _randomBytes(12);
    final box = await _aesGcm.encrypt(dekBytes, secretKey: newMaster, nonce: nonce);

    await _storage.write(
      key: AppConstants.secureMasterHashKey,
      value: base64Encode(await newMaster.extractBytes()),
    );
    await _storage.write(key: AppConstants.secureMasterSaltKey, value: base64Encode(salt));
    await _storage.write(
      key: AppConstants.secureWrappedDekKey,
      value: base64Encode(box.cipherText),
    );
    await _storage.write(key: AppConstants.secureDekNonceKey, value: base64Encode(nonce));
    await _storage.write(key: AppConstants.secureDekMacKey, value: base64Encode(box.mac.bytes));
    return true;
  }

  void lock() => _sessionDek = null;

  Future<EncryptedPayload> encryptText(String plainText) async {
    final dek = _sessionDek;
    if (dek == null) throw const VaultLockedException();
    final nonce = _randomBytes(12);
    final box = await _aesGcm.encrypt(utf8.encode(plainText), secretKey: dek, nonce: nonce);
    final combined = <int>[...box.cipherText, ...box.mac.bytes];
    return EncryptedPayload(
      cipherBase64: base64Encode(combined),
      ivBase64: base64Encode(nonce),
    );
  }

  Future<String> decryptText(String cipherBase64, String ivBase64) async {
    final dek = _sessionDek;
    if (dek == null) throw const VaultLockedException();
    try {
      final combined = base64Decode(cipherBase64);
      final cipher = combined.sublist(0, combined.length - 16);
      final mac = combined.sublist(combined.length - 16);
      final bytes = await _aesGcm.decrypt(
        SecretBox(cipher, nonce: base64Decode(ivBase64), mac: Mac(mac)),
        secretKey: dek,
      );
      return utf8.decode(bytes);
    } catch (_) {
      throw const SecurityException('تعذر فك تشفير البيانات المحفوظة');
    }
  }

  Future<SecretKey> _deriveKey(String password, List<int> salt) {
    return _pbkdf2.deriveKey(secretKey: SecretKey(utf8.encode(password)), nonce: salt);
  }

  List<int> _randomBytes(int length) {
    final rand = Random.secure();
    return List<int>.generate(length, (_) => rand.nextInt(256));
  }
}
