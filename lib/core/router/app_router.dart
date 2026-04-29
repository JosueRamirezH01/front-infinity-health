import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/presentation/provider/auth_provider.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/welcome_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/macros/presentation/screens/macro_calculator_screen.dart';
import '../../features/macros/presentation/screens/macro_detail_screen.dart';
import '../../features/macros/presentation/screens/macro_result_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_goal_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_activity_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_personal_screen.dart';
import '../../features/profile/presentation/screen/profile_screen.dart';
import '../../features/routines/presentation/screen/routine_detail_screen.dart';
import '../../features/routines/presentation/screen/routines_screen.dart';
import '../utils/main_shell.dart';

part 'app_router.g.dart';

// Rutas nombradas
class AppRoutes {
  static const welcome = '/';
  static const login = '/login';
  static const register = '/register';

  // Onboarding macros
  static const onboardingPersonal = '/onboarding/personal';
  static const onboardingGoal = '/onboarding/goal';
  static const onboardingActivity = '/onboarding/activity';
  static const macroResult = '/onboarding/result';

  // Shell (bottom nav)
  static const dashboard = '/dashboard';
  static const macros = '/macros';
  static const macroDetail = '/macros/detail';
  static const macroCalculator = '/macros/calculator';
  static const routines = '/routines';
  static const routineDetail = '/routines/:id';
  static const profile = '/profile';
}

@riverpod
GoRouter appRouter(AppRouterRef ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.welcome,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final isAuthenticated = authState.valueOrNull?.isAuthenticated ?? false;
      final isAuthRoute = state.matchedLocation == AppRoutes.welcome ||
          state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.register;
      if (!isAuthenticated && !isAuthRoute ) return AppRoutes.welcome;
      if (isAuthenticated && isAuthRoute) return AppRoutes.dashboard;
      return null;
    },
    routes: [
      // ── Auth ──
      GoRoute(
        path: AppRoutes.welcome,
        name: 'welcome',
        builder: (_, _) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        builder: (_, _) => const RegisterScreen(),
      ),

      // ── Onboarding macros (fuera del shell) ──
      GoRoute(
        path: AppRoutes.onboardingPersonal,
        name: 'onboarding-personal',
        builder: (_, _) => const OnboardingPersonalScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboardingGoal,
        name: 'onboarding-goal',
        builder: (_, _) => const OnboardingGoalScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboardingActivity,
        name: 'onboarding-activity',
        builder: (_, _) => const OnboardingActivityScreen(),
      ),
      GoRoute(
        path: AppRoutes.macroResult,
        name: 'macro-result',
        builder: (_, _) => const MacroResultScreen(),
      ),

      // ── Shell con bottom nav ──
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            name: 'dashboard',
            builder: (_, _) => const DashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.macros,
            name: 'macros',
            builder: (_, _) => const MacroDetailScreen(),
            routes: [
              GoRoute(
                path: 'calculator',
                name: 'macro-calculator',
                builder: (_, _) => const MacroCalculatorScreen(),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.routines,
            name: 'routines',
            builder: (_, _) => const RoutinesScreen(),
            routes: [
              GoRoute(
                path: ':id',
                name: 'routine-detail',
                builder: (context, state) => RoutineDetailScreen(
                  routineId: state.pathParameters['id'] ?? '',
                ),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.profile,
            name: 'profile',
            builder: (_, _) => const ProfileScreen(),
          ),
        ],
      ),
    ],
  );
}