class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}

class DatabaseAppException extends AppException {
  const DatabaseAppException([super.message = 'حدث خطأ أثناء التعامل مع قاعدة البيانات']);
}

class SecurityException extends AppException {
  const SecurityException([super.message = 'خطأ أمني أثناء التشفير أو فك التشفير']);
}

class VaultLockedException extends AppException {
  const VaultLockedException([super.message = 'الخزنة مقفلة، يرجى إدخال كلمة المرور الرئيسية']);
}

class FileStorageException extends AppException {
  const FileStorageException([super.message = 'حدث خطأ أثناء التعامل مع ملفات الصور']);
}

class BackupException extends AppException {
  const BackupException([super.message = 'حدث خطأ أثناء النسخ الاحتياطي أو الاستعادة']);
}
