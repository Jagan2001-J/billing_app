import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/network/api_client.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/product_repository.dart';
import 'data/repositories/shop_repository.dart';
import 'data/repositories/bill_repository.dart';
import 'viewmodels/theme_viewmodel.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/shop_viewmodel.dart';
import 'viewmodels/product_viewmodel.dart';
import 'viewmodels/billing_viewmodel.dart';
import 'viewmodels/history_viewmodel.dart';
import 'viewmodels/dashboard_viewmodel.dart';
import 'views/login/login_screen.dart';
import 'views/dashboard/dashboard_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize HTTP client
  final apiClient = ApiClient();

  // Initialize Repositories
  final authRepository = AuthRepository(apiClient);
  final productRepository = ProductRepository(apiClient);
  final shopRepository = ShopRepository(apiClient);
  final billRepository = BillRepository(apiClient);

  runApp(
    MultiProvider(
      providers: [
        // App settings and themes
        ChangeNotifierProvider(create: (_) => ThemeViewModel()),
        
        // Repositories dependency bindings
        Provider.value(value: authRepository),
        Provider.value(value: productRepository),
        Provider.value(value: shopRepository),
        Provider.value(value: billRepository),

        // ViewModels
        ChangeNotifierProvider(
          create: (context) => AuthViewModel(context.read<AuthRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) => ShopViewModel(context.read<ShopRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) => ProductViewModel(context.read<ProductRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) => BillingViewModel(context.read<BillRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) => HistoryViewModel(context.read<BillRepository>()),
        ),
        ChangeNotifierProvider(
          create: (context) => DashboardViewModel(context.read<BillRepository>()),
        ),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeVM = Provider.of<ThemeViewModel>(context);
    final authVM = Provider.of<AuthViewModel>(context);

    return MaterialApp(
      title: 'POS Billing System',
      debugShowCheckedModeBanner: false,
      
      // Dynamic Theme support
      themeMode: themeVM.themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,

      // Session Routing
      home: authVM.isAuthenticated ? const DashboardScreen() : const LoginScreen(),
    );
  }
}
