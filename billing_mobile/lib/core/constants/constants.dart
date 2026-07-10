class AppConstants {
  // Replace with your local machine's IP address for physical device debugging
  static const String defaultBaseUrl = 'http://10.0.2.2:8085'; 
  
  // Storage Keys
  static const String keyToken = 'jwt_auth_token';
  static const String keyUsername = 'logged_in_username';
  static const String keyThemeMode = 'app_theme_mode';
  static const String keyBaseUrl = 'api_base_url';
  
  // Print Settings Keys
  static const String keyPrinterType = 'printer_type'; // THERMAL_58, THERMAL_80, A4
  static const String keyPrinterConnection = 'printer_connection'; // BLUETOOTH, USB, WIFI
  static const String keyPrinterAddress = 'printer_address'; // IP, MAC, USB ID
  static const String keyPrintLogo = 'print_logo';
  static const String keyPrintFooter = 'print_footer';

  // API Endpoints
  static const String pathLogin = '/api/auth/login';
  static const String pathChangePassword = '/api/auth/change-password';
  static const String pathMe = '/api/auth/me';
  
  static const String pathShopProfile = '/api/shop/profile';
  
  static const String pathProducts = '/api/products';
  static const String pathProductsSearch = '/api/products/search';
  
  static const String pathBills = '/api/bills';
  static const String pathBillsHistory = '/api/bills/history';
  static const String pathBillsSearch = '/api/bills/search';
  
  static const String pathDashboardStats = '/api/dashboard/stats';
  
  static const String pathBackupExport = '/api/backup/export';
  static const String pathBackupRestore = '/api/backup/restore';
}
