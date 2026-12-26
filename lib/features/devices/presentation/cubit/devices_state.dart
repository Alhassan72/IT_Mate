import 'package:equatable/equatable.dart';
import '../../domain/entities/device_entity.dart';

enum DevicesStatus { initial, loading, loaded, error }

class DevicesState extends Equatable {
  const DevicesState({
    this.status = DevicesStatus.initial,
    this.devices = const [],
    this.query = '',
    this.filterType,
    this.errorMessage,
  });

  final DevicesStatus status;
  final List<DeviceEntity> devices;
  final String query;
  final DeviceType? filterType;
  final String? errorMessage;

  DevicesState copyWith({
    DevicesStatus? status,
    List<DeviceEntity>? devices,
    String? query,
    DeviceType? filterType,
    bool clearFilter = false,
    String? errorMessage,
  }) {
    return DevicesState(
      status: status ?? this.status,
      devices: devices ?? this.devices,
      query: query ?? this.query,
      filterType: clearFilter ? null : (filterType ?? this.filterType),
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, devices, query, filterType, errorMessage];
}
