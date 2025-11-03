import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:habit_tracker_lite/features/auth/presentation/login_page.dart';
import 'package:habit_tracker_lite/features/wallet/presentation/pages/dashboard_page.dart';
import 'package:habit_tracker_lite/features/wallet/presentation/pages/reports_page.dart';
import 'package:habit_tracker_lite/features/wallet/presentation/pages/transactions_list_page.dart';
import 'package:habit_tracker_lite/features/wallet/presentation/pages/add_transaction_page.dart';
import 'package:habit_tracker_lite/features/wallet/presentation/pages/categories_page.dart';
import 'package:habit_tracker_lite/features/wallet/presentation/pages/add_category_page.dart';
import 'package:habit_tracker_lite/features/wallet/presentation/pages/profile_page.dart';
import 'package:habit_tracker_lite/features/wallet/presentation/pages/transaction_detail_page.dart';
import 'package:habit_tracker_lite/app/shell.dart';
import 'package:habit_tracker_lite/features/auth/data/auth_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createRouter() {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/login',
    redirect: (context, state) async {
      final auth = AuthService(const FlutterSecureStorage());
      final signedIn = await auth.isSignedIn();
      final loggingIn = state.matchedLocation == '/login';
      if (!signedIn && !loggingIn) return '/login';
      if (signedIn && loggingIn) return '/';
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => WalletShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            name: 'dashboard',
            builder: (context, state) => const DashboardPage(),
          ),
          GoRoute(
            path: '/reports',
            name: 'reports',
            builder: (context, state) => const ReportsPage(),
          ),
          GoRoute(
            path: '/transactions',
            name: 'transactions',
            builder: (context, state) => const TransactionsListPage(),
          ),
          GoRoute(
            path: '/add',
            name: 'add',
            builder: (context, state) => const AddTransactionPage(),
          ),
          GoRoute(
            path: '/categories',
            name: 'categories',
            builder: (context, state) => const CategoriesPage(),
          ),
          GoRoute(
            path: '/categories/add',
            name: 'add_category',
            builder: (context, state) => const AddCategoryPage(),
          ),
          GoRoute(
            path: '/profile',
            name: 'profile',
            builder: (context, state) => const ProfilePage(),
          ),
        ],
      ),
      GoRoute(
        path: '/tx/:id',
        name: 'tx_detail',
        builder: (context, state) => TransactionDetailPage(id: state.pathParameters['id']!),
      ),
    ],
  );
}

