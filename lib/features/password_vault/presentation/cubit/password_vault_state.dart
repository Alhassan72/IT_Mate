import 'package:equatable/equatable.dart';
import '../../domain/entities/password_entity.dart';

enum VaultStatus { checking, setupRequired, locked, unlocked, loading, error }

class PasswordVaultState extends Equatable {
  const PasswordVaultState({
    this.status = VaultStatus.checking,
    this.passwords = const [],
    this.query = '',
    this.errorMessage,
  });

  final VaultStatus status;
  final List<PasswordEntity> passwords;
  final String query;
  final String? errorMessage;

  PasswordVaultState copyWith({
    VaultStatus? status,
    List<PasswordEntity>? passwords,
    String? query,
    String? errorMessage,
  }) {
    return PasswordVaultState(
      status: status ?? this.status,
      passwords: passwords ?? this.passwords,
      query: query ?? this.query,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, passwords, query, errorMessage];
}
