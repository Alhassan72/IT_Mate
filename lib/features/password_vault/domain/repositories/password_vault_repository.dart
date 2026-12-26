import '../../../../core/utils/result.dart';
import '../entities/password_entity.dart';

abstract class PasswordVaultRepository {
  Future<bool> hasMasterPassword();
  Future<Result<void>> setupMasterPassword(String masterPassword);
  Future<Result<bool>> unlock(String masterPassword);
  Future<Result<bool>> changeMasterPassword(String oldPwd, String newPwd);
  void lock();
  bool get isUnlocked;

  Future<Result<List<PasswordEntity>>> getPasswords({String query = ''});
  Future<Result<PasswordEntity>> savePassword(
    PasswordEntity entry, {
    required bool isNew,
  });
  Future<Result<void>> deletePassword(String id);
}
