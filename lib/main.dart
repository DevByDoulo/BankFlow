import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/routes.dart';
import 'core/notification_observer.dart';
import 'services/firebase_service.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/account_viewmodel.dart';
import 'viewmodels/transaction_viewmodel.dart';
import 'viewmodels/theme_viewmodel.dart';
import 'views/splash/splash_screen.dart';
import 'views/auth/login_screen.dart';
import 'views/client/dashboard_screen.dart';
import 'views/client/transfer_screen.dart';
import 'views/client/history_screen.dart';
import 'views/client/notifications_screen.dart';
import 'views/client/profile_screen.dart';
import 'views/admin/admin_dashboard_screen.dart';
import 'views/admin/accounts_list_screen.dart';
import 'views/admin/account_management_screen.dart';
import 'views/admin/create_account_screen.dart';
import 'views/admin/security_logs_screen.dart';
import 'views/settings/settings_screen.dart';
import 'views/auth/change_password_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await FirebaseService.initialize();

  if (!kIsWeb) {
    await NotificationService().initialize();
  }

  runApp(const BankFlowApp());
}

class BankFlowApp extends StatelessWidget {
  const BankFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => AccountViewModel()),
        ChangeNotifierProvider(create: (_) => TransactionViewModel()),
        ChangeNotifierProvider(create: (_) => ThemeViewModel()),
      ],
      child: Consumer<ThemeViewModel>(
        builder: (context, themeVM, _) {
          return MaterialApp(
            title: 'BankFlow',
            debugShowCheckedModeBanner: false,
            theme: themeVM.theme,
            initialRoute: AppRoutes.splash,
            routes: {
              AppRoutes.splash: (context) => const SplashScreen(),
              AppRoutes.login: (context) => const LoginScreen(),
              AppRoutes.changePassword: (context) =>
                  const ChangePasswordScreen(),

              // Client routes
              AppRoutes.dashboard: (context) => const DashboardScreen(),
              AppRoutes.transfer: (context) => const TransferScreen(),
              AppRoutes.history: (context) => const HistoryScreen(),
              AppRoutes.notifications: (context) => const NotificationsScreen(),
              AppRoutes.profile: (context) => const ProfileScreen(),

              // Admin routes
              AppRoutes.adminDashboard: (context) =>
                  const AdminDashboardScreen(),
              AppRoutes.accountsList: (context) => const AccountsListScreen(),
              AppRoutes.accountManagement: (context) =>
                  const AccountManagementScreen(),
              AppRoutes.createAccount: (context) => const CreateAccountScreen(),
              AppRoutes.securityLogs: (context) => const SecurityLogsScreen(),
              AppRoutes.settings: (context) => const SettingsScreen(),
            },
          );
        },
      ),
    );
  }
}
