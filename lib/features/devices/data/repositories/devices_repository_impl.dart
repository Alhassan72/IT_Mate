import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/device_entity.dart';
import '../../domain/repositories/devices_repository.dart';
import '../data_sources/devices_local_datasource.dart';
import '../models/device_model.dart';

class DevicesRepositoryImpl implements DevicesRepository {
  DevicesRepositoryImpl(this._local);
  final DevicesLocalDataSource _local;

  @override
  Future<Result<List<DeviceEntity>>> getDevices({
    String query = '',
    DeviceType? filterType,
  }) async {
    try {
      final list = await _local.getDevices(query: query, filterType: filterType);
      return Success(list);
    } catch (_) {
      return const Err(DatabaseFailure('تعذر تحميل قائمة الأجهزة'));
    }
  }

  @override
  Future<Result<DeviceEntity>> saveDevice(
    DeviceEntity device, {
    required bool isNew,
  }) async {
    try {
      final model = DeviceModel.fromEntity(device);
      if (isNew) {
        await _local.insert(model);
      } else {
        await _local.update(model);
      }
      return Success(model);
    } catch (_) {
      return const Err(DatabaseFailure('تعذر حفظ بيانات الجهاز'));
    }
  }

  @override
  Future<Result<void>> deleteDevice(String id) async {
    try {
      await _local.delete(id);
      return const Success(null);
    } catch (_) {
      return const Err(DatabaseFailure('تعذر حذف الجهاز'));
    }
  }

  @override
  Future<Result<void>> markOpened(String id) async {
    try {
      await _local.markOpened(id);
      return const Success(null);
    } catch (_) {
      return const Err(DatabaseFailure());
    }
  }
}
