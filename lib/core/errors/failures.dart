import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  const Failure(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}

class DatabaseFailure extends Failure {
  const DatabaseFailure([super.message = 'حدث خطأ في قاعدة البيانات المحلية']);
}

class SecurityFailure extends Failure {
  const SecurityFailure([super.message = 'كلمة المرور غير صحيحة أو تعذر فك التشفير']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class StorageFailure extends Failure {
  const StorageFailure([super.message = 'تعذر الوصول إلى الملف المطلوب']);
}

class BackupFailure extends Failure {
  const BackupFailure([super.message = 'تعذر إتمام عملية النسخ الاحتياطي']);
}
