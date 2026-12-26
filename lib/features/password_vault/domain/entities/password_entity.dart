import 'package:equatable/equatable.dart';

class PasswordEntity extends Equatable {
  const PasswordEntity({
    required this.id,
    required this.serviceName,
    required this.username,
    required this.password,
    required this.createdAt,
    required this.updatedAt,
    this.notes,
  });

  final String id;
  final String serviceName;
  final String username;
  final String password;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [
        id,
        serviceName,
        username,
        password,
        notes,
        createdAt,
        updatedAt,
      ];
}
