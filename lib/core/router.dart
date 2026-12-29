import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/onboarding/screens/onboarding_screen.dart';
import '../features/home/screens/home_screen.dart';
import '../features/chat/screens/chat_screen.dart';
import '../features/lawyer/screens/lawyer_profile_screen.dart';
import '../features/lawyer/screens/lawyer_profile_edit_screen.dart';
import '../features/lawyer/screens/lawyer_dashboard_screen.dart';
import '../features/admin/screens/admin_dashboard_screen.dart';
import '../features/admin/screens/admin_lawyer_verification_screen.dart';
import '../features/admin/screens/admin_user_management_screen.dart';
import '../features/booking/screens/book_consultation_screen.dart';
import '../features/booking/screens/booking_confirmed_screen.dart';
import '../features/document/screens/document_screen.dart';
import '../features/saved/screens/saved_screen.dart';
import '../features/notifications/screens/notifications_screen.dart';
import '../features/consultation/screens/consultation_screen.dart';
import '../features/consultation/screens/consultation_history_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../features/settings/screens/settings_screen.dart';
import '../features/help/screens/help_screen.dart';
import 'providers.dart';
import '../data/models/lawyer_model.dart';
import '../data/models/booking_model.dart';

CustomTransitionPage<T> _buildPageWithDefaultTransition<T>({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curvedAnimation =
          CurvedAnimation(parent: animation, curve: Curves.easeOut);
      return FadeTransition(
        opacity: curvedAnimation,
        child: SlideTransition(
          position:
              Tween<Offset>(begin: const Offset(0.04, 0), end: Offset.zero)
                  .animate(curvedAnimation),
          child: child,
        ),
      );
    },
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  final settings = ref.read(settingsProvider);
  final initialAuth = ref.read(authProvider);
  final initialLocation = initialAuth != null
      ? (initialAuth.role == 'lawyer'
          ? '/lawyer-dashboard'
          : initialAuth.role == 'admin'
              ? '/admin-dashboard'
              : '/home')
      : (settings.firstLaunchSeen ? '/home' : '/');
  return GoRouter(
    initialLocation: initialLocation,
    redirect: (context, state) {
      final loggingIn = ['/login', '/register', '/forgot-password', '/'].contains(state.matchedLocation);
      final auth = ref.read(authProvider);
      final isAuthenticated = auth != null;
      if (!isAuthenticated && !loggingIn) return '/login';
      if (isAuthenticated && loggingIn) {
        return auth.role == 'lawyer' ? '/lawyer-dashboard'
            : auth.role == 'admin' ? '/admin-dashboard'
            : '/home';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        name: 'onboarding',
        pageBuilder: (context, state) => _buildPageWithDefaultTransition(
            context: context, state: state, child: const OnboardingScreen()),
      ),
      GoRoute(
          path: '/login',
          name: 'login',
          pageBuilder: (c, s) => _buildPageWithDefaultTransition(
              context: c, state: s, child: const LoginScreen())),
      GoRoute(
          path: '/register',
          name: 'register',
          pageBuilder: (c, s) => _buildPageWithDefaultTransition(
              context: c, state: s, child: const RegisterScreen())),
      GoRoute(
          path: '/forgot-password',
          name: 'forgotPassword',
          pageBuilder: (c, s) => _buildPageWithDefaultTransition(
              context: c, state: s, child: const ForgotPasswordScreen())),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          // 0: Home (client)
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/home',
                name: 'home',
                pageBuilder: (c, s) => _buildPageWithDefaultTransition(
                    context: c, state: s, child: const HomeScreen()))
          ]),
          // 1: Chat (all roles)
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/chat',
                name: 'chat',
                pageBuilder: (c, s) {
                  final extra = s.extra as Map<String, dynamic>?;
                  return _buildPageWithDefaultTransition(
                      context: c,
                      state: s,
                      child: ChatScreen(initial: extra?['initial'] as String?));
                })
          ]),
          // 2: Riwayat / consultation history (client + admin)
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/consultation-history',
                name: 'consultationHistory',
                pageBuilder: (c, s) => _buildPageWithDefaultTransition(
                    context: c, state: s, child: const ConsultationHistoryScreen()))
          ]),
          // 3: Profile (all roles)
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/profile',
                name: 'profile',
                pageBuilder: (c, s) => _buildPageWithDefaultTransition(
                    context: c, state: s, child: const ProfileScreen()))
          ]),
          // 4: Lawyer dashboard (lawyer only)
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/lawyer-dashboard',
                name: 'lawyerDashboard',
                pageBuilder: (c, s) => _buildPageWithDefaultTransition(
                    context: c, state: s,
                    child: const LawyerDashboardScreen()))
          ]),
          // 5: Admin dashboard (admin only)
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/admin-dashboard',
                name: 'adminDashboard',
                pageBuilder: (c, s) => _buildPageWithDefaultTransition(
                    context: c, state: s,
                    child: const AdminDashboardScreen()))
          ]),
        ],
      ),
      GoRoute(
          path: '/consultation',
          name: 'consultation',
          pageBuilder: (c, s) => _buildPageWithDefaultTransition(
              context: c, state: s, child: const ConsultationScreen())),
      GoRoute(
          path: '/lawyer/:id',
          name: 'lawyer',
          pageBuilder: (c, s) {
            final extra = s.extra as Map<String, dynamic>?;
            return _buildPageWithDefaultTransition(
                context: c,
                state: s,
                child: LawyerProfileScreen(
                    lawyer: extra?['lawyer'] as LawyerModel));
          }),
      GoRoute(
          path: '/lawyer-profile-edit',
          name: 'lawyerProfileEdit',
          pageBuilder: (c, s) {
            final extra = s.extra as Map<String, dynamic>?;
            return _buildPageWithDefaultTransition(
                context: c,
                state: s,
                child: LawyerProfileEditScreen(
                    lawyer: extra?['lawyer'] as LawyerModel?));
          }),
      GoRoute(
          path: '/admin-user-management',
          name: 'adminUserManagement',
          pageBuilder: (c, s) => _buildPageWithDefaultTransition(
              context: c, state: s, child: const AdminUserManagementScreen())),
      GoRoute(
          path: '/admin-lawyer-verification',
          name: 'adminLawyerVerification',
          pageBuilder: (c, s) => _buildPageWithDefaultTransition(
              context: c, state: s, child: const AdminLawyerVerificationScreen())),
      GoRoute(
          path: '/book',
          name: 'book',
          pageBuilder: (c, s) {
            final extra = s.extra as Map<String, dynamic>?;
            return _buildPageWithDefaultTransition(
                context: c,
                state: s,
                child: BookConsultationScreen(
                    lawyer: extra?['lawyer'] as LawyerModel));
          }),
      GoRoute(
          path: '/booking-confirmed',
          name: 'bookingConfirmed',
          pageBuilder: (c, s) {
            final extra = s.extra as Map<String, dynamic>?;
            return _buildPageWithDefaultTransition(
                context: c,
                state: s,
                child: BookingConfirmedScreen(
                    booking: extra?['booking'] as BookingModel));
          }),
      GoRoute(
          path: '/document',
          name: 'document',
          pageBuilder: (c, s) {
            final extra = s.extra as Map<String, dynamic>?;
            return _buildPageWithDefaultTransition(
                context: c,
                state: s,
                child: DocumentScreen(
                    topicTitle: extra?['topicTitle'] as String? ?? ''));
          }),
      GoRoute(
          path: '/saved',
          name: 'saved',
          pageBuilder: (c, s) => _buildPageWithDefaultTransition(
              context: c, state: s, child: const SavedScreen())),
      GoRoute(
          path: '/notifications',
          name: 'notifications',
          pageBuilder: (c, s) => _buildPageWithDefaultTransition(
              context: c, state: s, child: const NotificationsScreen())),
      GoRoute(
          path: '/settings',
          name: 'settings',
          pageBuilder: (c, s) => _buildPageWithDefaultTransition(
              context: c, state: s, child: const SettingsScreen())),
      GoRoute(
          path: '/help',
          name: 'help',
          pageBuilder: (c, s) => _buildPageWithDefaultTransition(
              context: c, state: s, child: const HelpScreen())),
    ],
  );
});
