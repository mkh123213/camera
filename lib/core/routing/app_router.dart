import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/apartments/presentation/screens/apartment_detail_screen.dart';
import '../../features/apartments/presentation/screens/apartments_screen.dart';
import '../../features/audit_log/presentation/screens/audit_log_screen.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/cameras/presentation/screens/cameras_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/owner_portal/presentation/screens/owner_portal_screen.dart';
import '../../features/projects/presentation/screens/project_detail_screen.dart';
import '../../features/projects/presentation/screens/projects_screen.dart';
import '../../features/shell/presentation/screens/shell_screen.dart';
import 'app_routes.dart';

class AppRouter {
  AppRouter._();

  static GoRouter router(AuthCubit authCubit) => GoRouter(
        initialLocation: AppRoutes.dashboard,
        refreshListenable: GoRouterRefreshStream(authCubit.stream),
        redirect: (context, state) {
          final auth = authCubit.state;
          final isAuthRoute = state.matchedLocation == AppRoutes.login ||
              state.matchedLocation == AppRoutes.register ||
              state.matchedLocation == AppRoutes.forgotPassword;

          if (!auth.isAuthenticated && !isAuthRoute) return AppRoutes.login;
          if (auth.isAuthenticated && isAuthRoute) return AppRoutes.dashboard;
          return null;
        },
        routes: [
          GoRoute(
            path: AppRoutes.login,
            builder: (_, __) => const LoginScreen(),
          ),
          GoRoute(
            path: AppRoutes.register,
            builder: (_, __) => const RegisterScreen(),
          ),
          GoRoute(
            path: AppRoutes.forgotPassword,
            builder: (_, __) => const ForgotPasswordScreen(),
          ),
          ShellRoute(
            builder: (_, __, child) => ShellScreen(child: child),
            routes: [
              GoRoute(
                path: AppRoutes.dashboard,
                builder: (_, __) => const DashboardScreen(),
              ),
              GoRoute(
                path: AppRoutes.projects,
                builder: (_, __) => const ProjectsScreen(),
              ),
              GoRoute(
                path: AppRoutes.projectDetail,
                builder: (_, state) => ProjectDetailScreen(
                    projectId: state.pathParameters['id']!),
              ),
              GoRoute(
                path: AppRoutes.apartments,
                builder: (_, __) => const ApartmentsScreen(),
              ),
              GoRoute(
                path: AppRoutes.apartmentDetail,
                builder: (_, state) => ApartmentDetailScreen(
                    apartmentId: state.pathParameters['id']!),
              ),
              GoRoute(
                path: AppRoutes.cameras,
                builder: (_, __) => const CamerasScreen(),
              ),
              GoRoute(
                path: AppRoutes.auditLog,
                builder: (_, __) => const AuditLogScreen(),
              ),
              GoRoute(
                path: AppRoutes.ownerPortal,
                builder: (_, __) => const OwnerPortalScreen(),
              ),
            ],
          ),
        ],
      );
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream stream) {
    stream.listen((_) => notifyListeners());
  }
}
