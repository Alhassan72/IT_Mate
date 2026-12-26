abstract final class AppConstants {
  static const String appName = 'IT Mate';
  static const String appVersion = 'v1.0.0';
  static const String dbName = 'it_mate.db';
  static const int dbVersion = 1;

  // Settings keys
  static const String keyThemeMode = 'theme_mode';
  static const String keyAutoLockMinutes = 'auto_lock_minutes';
  static const int defaultAutoLockMinutes = 5;
  static const int clipboardClearSeconds = 30;

  // Secure Storage keys
  static const String secureMasterHashKey = 'vault_master_hash';
  static const String secureMasterSaltKey = 'vault_master_salt';
  static const String secureWrappedDekKey = 'vault_wrapped_dek';
  static const String secureDekNonceKey = 'vault_dek_nonce';
  static const String secureDekMacKey = 'vault_dek_mac';

  // Default Problem Categories
  static const List<Map<String, String>> defaultCategories = [
    {'id': 'cat-windows', 'name': 'Windows', 'color': '16A34A'},
    {'id': 'cat-network', 'name': 'Network', 'color': 'EA580C'},
    {'id': 'cat-printers', 'name': 'Printers', 'color': '0284C7'},
    {'id': 'cat-scanners', 'name': 'Scanners', 'color': 'D97706'},
    {'id': 'cat-hardware', 'name': 'Hardware', 'color': '7C3AED'},
    {'id': 'cat-software', 'name': 'Software', 'color': '2563EB'},
    {'id': 'cat-domain', 'name': 'Domain & Users', 'color': '1E40AF'},
    {'id': 'cat-other', 'name': 'Other', 'color': '64748B'},
  ];

  // Auto-lock options (minutes, 0 = lock on app close)
  static const List<int> autoLockOptions = [1, 5, 10, 15, 0];
}
