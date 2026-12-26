import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

enum DeviceType {
  desktop,
  laptop,
  printer,
  scanner;

  String get dbValue => name;

  String get labelAr => switch (this) {
        desktop => 'كمبيوتر مكتبي',
        laptop => 'لابتوب',
        printer => 'طابعة',
        scanner => 'Scanner',
      };

  String get shortLabelAr => switch (this) {
        desktop => 'كمبيوتر',
        laptop => 'لابتوب',
        printer => 'طابعة',
        scanner => 'Scanner',
      };

  String get cardHint => switch (this) {
        desktop => 'اسم الماكينة والمستخدم وIP',
        laptop => 'جهاز محمول وبيانات الموظف',
        printer => 'اسم الطابعة والقسم وIP',
        scanner => 'ماسح ضوئي شبكي وIP',
      };

  bool get isComputer => this == desktop || this == laptop;

  IconData get icon => switch (this) {
        desktop => Icons.desktop_windows_outlined,
        laptop => Icons.laptop_mac_outlined,
        printer => Icons.print_outlined,
        scanner => Icons.scanner_outlined,
      };

  Color get tintColor => switch (this) {
        desktop => AppColors.desktopTint,
        laptop => AppColors.laptopTint,
        printer => AppColors.printerTint,
        scanner => AppColors.scannerTint,
      };

  Color get iconColor => switch (this) {
        desktop => AppColors.desktopIcon,
        laptop => AppColors.laptopIcon,
        printer => AppColors.printerIcon,
        scanner => AppColors.scannerIcon,
      };

  static DeviceType fromDb(String value) => DeviceType.values.firstWhere(
        (e) => e.name == value,
        orElse: () => DeviceType.desktop,
      );
}

class DeviceEntity extends Equatable {
  const DeviceEntity({
    required this.id,
    required this.type,
    required this.department,
    required this.createdAt,
    required this.updatedAt,
    this.userName,
    this.deviceName,
    this.windowsUsername,
    this.computerName,
    this.deviceModel,
    this.ipAddress,
    this.lastOpenedAt,
  });

  final String id;
  final DeviceType type;
  final String? userName;
  final String? deviceName;
  final String department;
  final String? windowsUsername;
  final String? computerName;
  final String? deviceModel;
  final String? ipAddress;
  final DateTime? lastOpenedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get displayTitle {
    if (type.isComputer) {
      final host = (computerName ?? '').trim();
      final user = (userName ?? '').trim();
      if (host.isNotEmpty && user.isNotEmpty) return '$host ($user)';
      if (host.isNotEmpty) return host;
      if (user.isNotEmpty) return user;
      return type.labelAr;
    }
    return (deviceName ?? '').trim().isNotEmpty ? deviceName!.trim() : type.labelAr;
  }

  @override
  List<Object?> get props => [
        id,
        type,
        userName,
        deviceName,
        department,
        windowsUsername,
        computerName,
        deviceModel,
        ipAddress,
        lastOpenedAt,
        createdAt,
        updatedAt,
      ];
}
