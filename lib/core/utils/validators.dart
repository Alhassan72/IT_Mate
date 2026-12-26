abstract final class Validators {
  static String? required(String? value, {String label = 'هذا الحقل'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label مطلوب';
    }
    return null;
  }

  static String? optionalIpAddress(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final trimmed = value.trim();
    final parts = trimmed.split('.');
    if (parts.length != 4) {
      return 'صيغة عنوان IP غير صحيحة (مثال: 192.168.1.10)';
    }
    for (final part in parts) {
      final num = int.tryParse(part);
      if (num == null || num < 0 || num > 255) {
        return 'صيغة عنوان IP غير صحيحة (كل جزء بين 0 و 255)';
      }
      if (part.length > 1 && part.startsWith('0')) {
        return 'صيغة عنوان IP غير صحيحة';
      }
    }
    return null;
  }

  static String? masterPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال كلمة المرور الرئيسية';
    }
    if (value.length < 4) {
      return 'كلمة المرور يجب أن تكون 4 أحرف على الأقل';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value != original) {
      return 'كلمتا المرور غير متطابقتين';
    }
    return null;
  }
}
