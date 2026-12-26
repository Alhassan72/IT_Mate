import '../../../../core/utils/result.dart';
import '../entities/device_entity.dart';

abstract class DevicesRepository {
  Future<Result<List<DeviceEntity>>> getDevices({
    String query = '',
    DeviceType? filterType,
  });
  Future<Result<DeviceEntity>> saveDevice(DeviceEntity device, {required bool isNew});
  Future<Result<void>> deleteDevice(String id);
  Future<Result<void>> markOpened(String id);
}
