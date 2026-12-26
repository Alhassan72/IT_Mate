import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/device_entity.dart';

class DeviceModel extends DeviceEntity {
  const DeviceModel({
    required super.id,
    required super.type,
    required super.department,
    required super.createdAt,
    required super.updatedAt,
    super.userName,
    super.deviceName,
    super.windowsUsername,
    super.computerName,
    super.deviceModel,
    super.ipAddress,
    super.lastOpenedAt,
  });

  factory DeviceModel.fromEntity(DeviceEntity e) => DeviceModel(
        id: e.id,
        type: e.type,
        userName: e.userName,
        deviceName: e.deviceName,
        department: e.department,
        windowsUsername: e.windowsUsername,
        computerName: e.computerName,
        deviceModel: e.deviceModel,
        ipAddress: e.ipAddress,
        lastOpenedAt: e.lastOpenedAt,
        createdAt: e.createdAt,
        updatedAt: e.updatedAt,
      );

  factory DeviceModel.fromMap(Map<String, dynamic> map) => DeviceModel(
        id: map['id'] as String,
        type: DeviceType.fromDb(map['device_type'] as String),
        userName: map['user_name'] as String?,
        deviceName: map['device_name'] as String?,
        department: (map['department'] as String?) ?? '',
        windowsUsername: map['windows_username'] as String?,
        computerName: map['computer_name'] as String?,
        deviceModel: map['device_model'] as String?,
        ipAddress: map['ip_address'] as String?,
        lastOpenedAt: map['last_opened_at'] != null
            ? DateFormatter.parseIso(map['last_opened_at'] as String?)
            : null,
        createdAt: DateFormatter.parseIso(map['created_at'] as String?),
        updatedAt: DateFormatter.parseIso(map['updated_at'] as String?),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'device_type': type.dbValue,
        'user_name': userName,
        'device_name': deviceName,
        'department': department,
        'windows_username': windowsUsername,
        'computer_name': computerName,
        'device_model': deviceModel,
        'ip_address': ipAddress,
        'last_opened_at': lastOpenedAt?.toIso8601String(),
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };
}
