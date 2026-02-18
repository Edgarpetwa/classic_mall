import 'package:flutter/material.dart';

import 'theme.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/tenants_list_screen.dart';
import 'screens/tenant_details_screen.dart';
import 'screens/contract_renewal_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/tenant_form_screen.dart';

void main() {
  runApp(const ClassicMallApp());
}

class ClassicMallApp extends StatelessWidget {
  const ClassicMallApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Classic Mall',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      initialRoute: SplashScreen.routeName,
      routes: {
        SplashScreen.routeName: (_) => const SplashScreen(),
        LoginScreen.routeName: (_) => const LoginScreen(),
        DashboardScreen.routeName: (_) => const DashboardScreen(),
        TenantsListScreen.routeName: (_) => const TenantsListScreen(),
        TenantDetailsScreen.routeName: (_) => const TenantDetailsScreen(),
        ContractRenewalScreen.routeName: (_) => const ContractRenewalScreen(),
        NotificationsScreen.routeName: (_) => const NotificationsScreen(),
        ProfileScreen.routeName: (_) => const ProfileScreen(),
        TenantFormScreen.routeName: (_) => const TenantFormScreen(),
      },
    );
  }
}

