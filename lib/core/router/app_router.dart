import 'package:go_router/go_router.dart';

import '../../models/transaction_model.dart';
import '../../providers/auth_provider.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/history/history_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/home/main_shell.dart';
import '../../screens/profile/category_manage_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/profile/settings_screen.dart';
import '../../screens/profile/wallet_manage_screen.dart';
import '../../screens/splash/splash_screen.dart';
import '../../screens/statistics/statistics_screen.dart';
import '../../screens/transactions/transaction_form_screen.dart';

/// Router dengan redirect berdasarkan status autentikasi
GoRouter createRouter(AuthProvider auth) {
  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: auth,
    redirect: (context, state) {
      final location = state.matchedLocation;
      if (location == '/splash') return null;

      final isAuthPage = location == '/login' || location == '/register';
      if (!auth.isLoggedIn && !isAuthPage) return '/login';
      if (auth.isLoggedIn && isAuthPage) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => MainShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/history', builder: (_, _) => const HistoryScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/statistics',
              builder: (_, _) => const StatisticsScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
          ]),
        ],
      ),
      GoRoute(
        path: '/transaksi/tambah',
        builder: (_, _) => const TransactionFormScreen(),
      ),
      GoRoute(
        path: '/transaksi/ubah',
        builder: (_, state) =>
            TransactionFormScreen(transaction: state.extra as TransactionModel?),
      ),
      GoRoute(path: '/dompet', builder: (_, _) => const WalletManageScreen()),
      GoRoute(
        path: '/kategori',
        builder: (_, _) => const CategoryManageScreen(),
      ),
      GoRoute(path: '/pengaturan', builder: (_, _) => const SettingsScreen()),
    ],
  );
}
