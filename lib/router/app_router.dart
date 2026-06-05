import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/user_role.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/parent_register_screen.dart';
import '../screens/auth/splash_screen.dart';
import '../screens/parent/child_detail_screen.dart';
import '../screens/parent/children_list_screen.dart';
import '../screens/parent/emergency_panel_screen.dart';
import '../screens/parent/generate_qr_screen.dart';
import '../screens/parent/child_location_screen.dart';
import '../screens/parent/parent_home_screen.dart';
import '../screens/parent/parent_profile_screen.dart';
import '../screens/parent/pickup_history_screen.dart';
import '../screens/parent/qr_display_screen.dart';
import '../screens/parent/share_qr_screen.dart';
import '../screens/parent/trusted_contact_form_screen.dart';
import '../screens/parent/trusted_contacts_screen.dart';
import '../screens/teacher/daily_exit_control_screen.dart';
import '../screens/teacher/qr_scanner_screen.dart';
import '../screens/teacher/qr_validation_screen.dart';
import '../screens/teacher/teacher_home_screen.dart';
import '../state/auth_state.dart';

class AppRouter {
  AppRouter._();

  static GoRouter build(AuthState authState) {
    return GoRouter(
      initialLocation: '/',
      refreshListenable: authState,
      redirect: (context, state) {
        final loggedIn = authState.isAuthenticated;
        final loc = state.matchedLocation;
        final isAuthFlow =
            loc == '/' || loc.startsWith('/login') || loc.startsWith('/register');

        if (!loggedIn && !isAuthFlow) return '/';
        if (loggedIn && isAuthFlow) {
          return authState.user!.role == UserRole.parent
              ? '/parent/home'
              : '/teacher/home';
        }
        return null;
      },
      errorBuilder: (context, state) => Scaffold(
        body: Center(child: Text('Ruta no encontrada: ${state.uri}')),
      ),
      routes: [
        GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
        GoRoute(
          path: '/login/:role',
          builder: (_, state) {
            final role = UserRole.fromString(state.pathParameters['role']) ?? UserRole.parent;
            return LoginScreen(role: role);
          },
        ),
        GoRoute(
          path: '/register/parent',
          builder: (_, __) => const ParentRegisterScreen(),
        ),

        // PARENT
        GoRoute(path: '/parent/home', builder: (_, __) => const ParentHomeScreen()),
        GoRoute(path: '/parent/children', builder: (_, __) => const ChildrenListScreen()),
        GoRoute(
          path: '/parent/child/:id',
          builder: (_, state) => ChildDetailScreen(childId: state.pathParameters['id']!),
        ),
        GoRoute(path: '/parent/generate-qr', builder: (_, __) => const GenerateQrScreen()),
        GoRoute(
          path: '/parent/qr-display',
          builder: (_, state) {
            final extra = state.extra as Map?;
            return QrDisplayScreen(initialArgs: extra?.cast<String, dynamic>());
          },
        ),
        GoRoute(
          path: '/parent/share-qr',
          builder: (_, state) {
            final extra = state.extra as Map?;
            return ShareQrScreen(args: extra?.cast<String, dynamic>() ?? const {});
          },
        ),
        GoRoute(path: '/parent/contacts', builder: (_, __) => const TrustedContactsScreen()),
        GoRoute(
          path: '/parent/contacts/new',
          builder: (_, __) => const TrustedContactFormScreen(),
        ),
        GoRoute(
          path: '/parent/contacts/:id',
          builder: (_, state) => TrustedContactFormScreen(contactId: state.pathParameters['id']),
        ),
        GoRoute(path: '/parent/history', builder: (_, __) => const PickupHistoryScreen()),
        GoRoute(path: '/parent/emergency', builder: (_, __) => const EmergencyPanelScreen()),
        GoRoute(
          path: '/parent/child-location/:id',
          builder: (_, state) => ChildLocationScreen(childId: state.pathParameters['id']!),
        ),
        GoRoute(path: '/parent/profile', builder: (_, __) => const ParentProfileScreen()),

        // TEACHER
        GoRoute(path: '/teacher/home', builder: (_, __) => const TeacherHomeScreen()),
        GoRoute(path: '/teacher/scanner', builder: (_, __) => const QrScannerScreen()),
        GoRoute(
          path: '/teacher/validation',
          builder: (_, state) {
            final extra = state.extra as Map?;
            return QrValidationScreen(args: extra?.cast<String, dynamic>() ?? const {});
          },
        ),
        GoRoute(path: '/teacher/exit-control', builder: (_, __) => const DailyExitControlScreen()),
      ],
    );
  }
}

/// Helper used inside route builders. Provides MultiProvider-backed root.
class AppProviders extends StatelessWidget {
  final Widget child;
  const AppProviders({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthState()),
      ],
      child: child,
    );
  }
}
