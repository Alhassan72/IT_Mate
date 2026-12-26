import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/device_entity.dart';
import '../../domain/repositories/devices_repository.dart';
import 'devices_state.dart';

class DevicesCubit extends Cubit<DevicesState> {
  DevicesCubit(this._repository, {this.onDataChanged})
      : super(const DevicesState());

  final DevicesRepository _repository;
  final void Function()? onDataChanged;
  final _uuid = const Uuid();

  Future<void> loadDevices({
    String? query,
    DeviceType? filterType,
    bool clearFilter = false,
  }) async {
    final nextQuery = query ?? state.query;
    final nextFilter = clearFilter ? null : (filterType ?? state.filterType);
    emit(state.copyWith(
      status: DevicesStatus.loading,
      query: nextQuery,
      filterType: nextFilter,
      clearFilter: nextFilter == null,
    ));

    final result = await _repository.getDevices(
      query: nextQuery,
      filterType: nextFilter,
    );
    result.when(
      success: (list) => emit(
        state.copyWith(status: DevicesStatus.loaded, devices: list),
      ),
      failure: (f) => emit(
        state.copyWith(status: DevicesStatus.error, errorMessage: f.message),
      ),
    );
  }

  Future<bool> saveDevice({
    DeviceEntity? existing,
    required DeviceType type,
    required String department,
    String? userName,
    String? deviceName,
    String? windowsUsername,
    String? computerName,
    String? deviceModel,
    String? ipAddress,
  }) async {
    final now = DateTime.now();
    final ip = (ipAddress ?? '').trim();
    final entity = DeviceEntity(
      id: existing?.id ?? _uuid.v4(),
      type: type,
      department: department.trim(),
      userName: _nullIfEmpty(userName),
      deviceName: _nullIfEmpty(deviceName),
      windowsUsername: _nullIfEmpty(windowsUsername),
      computerName: _nullIfEmpty(computerName),
      deviceModel: _nullIfEmpty(deviceModel),
      ipAddress: ip.isEmpty ? null : ip,
      lastOpenedAt: existing?.lastOpenedAt,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    final result = await _repository.saveDevice(entity, isNew: existing == null);
    return result.when(
      success: (_) {
        loadDevices();
        onDataChanged?.call();
        return true;
      },
      failure: (f) {
        emit(state.copyWith(errorMessage: f.message));
        return false;
      },
    );
  }

  Future<bool> deleteDevice(String id) async {
    final result = await _repository.deleteDevice(id);
    return result.when(
      success: (_) {
        loadDevices();
        onDataChanged?.call();
        return true;
      },
      failure: (f) {
        emit(state.copyWith(errorMessage: f.message));
        return false;
      },
    );
  }

  Future<void> markOpened(String id) => _repository.markOpened(id);

  String? _nullIfEmpty(String? v) {
    final t = (v ?? '').trim();
    return t.isEmpty ? null : t;
  }
}
