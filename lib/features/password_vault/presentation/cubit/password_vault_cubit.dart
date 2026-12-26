import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/password_entity.dart';
import '../../domain/repositories/password_vault_repository.dart';
import 'password_vault_state.dart';

class PasswordVaultCubit extends Cubit<PasswordVaultState> {
  PasswordVaultCubit(this._repository, {this.onDataChanged})
      : super(const PasswordVaultState());

  final PasswordVaultRepository _repository;
  final void Function()? onDataChanged;
  final _uuid = const Uuid();

  Future<void> checkVault() async {
    emit(state.copyWith(status: VaultStatus.checking));
    final hasMaster = await _repository.hasMasterPassword();
    if (!hasMaster) {
      emit(state.copyWith(status: VaultStatus.setupRequired));
      return;
    }
    if (_repository.isUnlocked) {
      await loadPasswords();
    } else {
      emit(state.copyWith(status: VaultStatus.locked));
    }
  }

  Future<bool> setupMaster(String password) async {
    final res = await _repository.setupMasterPassword(password);
    return res.when(
      success: (_) {
        loadPasswords();
        return true;
      },
      failure: (f) {
        emit(state.copyWith(errorMessage: f.message));
        return false;
      },
    );
  }

  Future<bool> unlock(String password) async {
    final res = await _repository.unlock(password);
    return res.when(
      success: (ok) {
        if (ok) {
          loadPasswords();
          return true;
        }
        emit(state.copyWith(
          status: VaultStatus.locked,
          errorMessage: 'كلمة المرور الرئيسية غير صحيحة',
        ));
        return false;
      },
      failure: (f) {
        emit(state.copyWith(status: VaultStatus.locked, errorMessage: f.message));
        return false;
      },
    );
  }

  void lock() {
    _repository.lock();
    emit(const PasswordVaultState(status: VaultStatus.locked));
  }

  Future<void> loadPasswords({String? query}) async {
    final q = query ?? state.query;
    emit(state.copyWith(status: VaultStatus.loading, query: q));
    final res = await _repository.getPasswords(query: q);
    res.when(
      success: (list) => emit(
        state.copyWith(status: VaultStatus.unlocked, passwords: list),
      ),
      failure: (f) => emit(
        state.copyWith(status: VaultStatus.error, errorMessage: f.message),
      ),
    );
  }

  Future<bool> savePassword({
    PasswordEntity? existing,
    required String serviceName,
    required String username,
    required String password,
    String? notes,
  }) async {
    final now = DateTime.now();
    final entry = PasswordEntity(
      id: existing?.id ?? _uuid.v4(),
      serviceName: serviceName.trim(),
      username: username.trim(),
      password: password,
      notes: (notes ?? '').trim().isEmpty ? null : notes!.trim(),
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );
    final res = await _repository.savePassword(entry, isNew: existing == null);
    return res.when(
      success: (_) {
        loadPasswords();
        onDataChanged?.call();
        return true;
      },
      failure: (f) {
        emit(state.copyWith(errorMessage: f.message));
        return false;
      },
    );
  }

  Future<bool> deletePassword(String id) async {
    final res = await _repository.deletePassword(id);
    return res.when(
      success: (_) {
        loadPasswords();
        onDataChanged?.call();
        return true;
      },
      failure: (f) {
        emit(state.copyWith(errorMessage: f.message));
        return false;
      },
    );
  }
}
