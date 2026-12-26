import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/security/vault_crypto_service.dart';
import '../../../../core/security/vault_session_manager.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/password_entity.dart';
import '../../domain/repositories/password_vault_repository.dart';
import '../data_sources/password_vault_local_datasource.dart';

class PasswordVaultRepositoryImpl implements PasswordVaultRepository {
  PasswordVaultRepositoryImpl(this._local, this._crypto, this._session);

  final PasswordVaultLocalDataSource _local;
  final VaultCryptoService _crypto;
  final VaultSessionManager _session;

  @override
  bool get isUnlocked => _crypto.isUnlocked;

  @override
  Future<bool> hasMasterPassword() => _crypto.hasMasterPassword();

  @override
  Future<Result<void>> setupMasterPassword(String masterPassword) async {
    try {
      await _crypto.setupMasterPassword(masterPassword);
      _session.onUnlocked();
      return const Success(null);
    } catch (_) {
      return const Err(SecurityFailure('تعذر إعداد كلمة المرور الرئيسية'));
    }
  }

  @override
  Future<Result<bool>> unlock(String masterPassword) async {
    try {
      final ok = await _crypto.unlock(masterPassword);
      if (ok) _session.onUnlocked();
      return Success(ok);
    } catch (_) {
      return const Err(SecurityFailure());
    }
  }

  @override
  Future<Result<bool>> changeMasterPassword(String oldPwd, String newPwd) async {
    try {
      final ok = await _crypto.changeMasterPassword(oldPwd, newPwd);
      return Success(ok);
    } catch (_) {
      return const Err(SecurityFailure('تعذر تغيير كلمة المرور الرئيسية'));
    }
  }

  @override
  void lock() => _session.lock();

  @override
  Future<Result<List<PasswordEntity>>> getPasswords({String query = ''}) async {
    try {
      final list = await _local.getPasswords(query: query);
      return Success(list);
    } on VaultLockedException catch (e) {
      return Err(SecurityFailure(e.message));
    } catch (_) {
      return const Err(DatabaseFailure('تعذر تحميل كلمات المرور'));
    }
  }

  @override
  Future<Result<PasswordEntity>> savePassword(
    PasswordEntity entry, {
    required bool isNew,
  }) async {
    try {
      await _local.save(entry, isNew: isNew);
      return Success(entry);
    } catch (_) {
      return const Err(DatabaseFailure('تعذر حفظ كلمة المرور'));
    }
  }

  @override
  Future<Result<void>> deletePassword(String id) async {
    try {
      await _local.delete(id);
      return const Success(null);
    } catch (_) {
      return const Err(DatabaseFailure('تعذر حذف كلمة المرور'));
    }
  }
}
