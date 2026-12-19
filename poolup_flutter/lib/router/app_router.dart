import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/impact/city_impact_screen.dart';
import '../features/map/map_demo_screen.dart';
import '../features/invite/invite_screen.dart';
import '../features/live/live_screen.dart';
import '../features/schedule/schedule_screen.dart';
import '../features/safety/safety_screen.dart';
import '../features/voice/voice_assistant_screen.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../screens/admin_screen.dart';
import '../screens/backup_matches_screen.dart';
import '../screens/crew_screen.dart';
import '../screens/home_screen.dart';
import '../screens/intro_screen.dart';
import '../screens/leaderboard_screen.dart';
import '../screens/login_screen.dart';
import '../screens/matches_screen.dart';
import '../screens/org_screen.dart';
import '../screens/payments_screen.dart';
import '../screens/plan_commute_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/requests_screen.dart';
import '../screens/rewards_screen.dart';
import '../screens/ride_complete_screen.dart';
import '../screens/signup_screen.dart';
import '../screens/split_upi_screen.dart';
import '../screens/today_ride_screen.dart';
import '../widgets/responsive_shell.dart';

class _RouterRefresh extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefresh();
  ref.listen<SessionState>(sessionProvider, (_, __) => refreshNotifier.refresh());
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: '/intro',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final session = ref.read(sessionProvider);
      if (!session.initialized) return null;
      final loc = state.uri.path;
      final isAuthRoute =
          loc == '/intro' || loc == '/login' || loc == '/signup' || loc == '/map-demo';
      if (session.isLoggedIn && loc == '/intro') {
        return '/home';
      }
      if (!session.isLoggedIn && !isAuthRoute) {
        return '/intro';
      }
      return null;
    },
    routes: [
      ShellRoute(
        builder: (context, state, child) =>
            ResponsiveMobileFrame(child: child),
        routes: [
          GoRoute(
            path: '/intro',
            builder: (_, _) => const IntroScreen(),
          ),
          GoRoute(
            path: '/login',
            builder: (_, _) => const LoginScreen(),
          ),
          GoRoute(
            path: '/signup',
            builder: (_, state) =>
                SignupScreen(phone: state.extra as String?),
          ),
          ShellRoute(
            builder: (context, state, child) => MainTabShell(child: child),
            routes: [
              GoRoute(
                path: '/home',
                builder: (_, _) => const HomeScreen(),
              ),
              GoRoute(
                path: '/ride/:id',
                builder: (_, state) => TodayRideScreen(
                  rideId: int.tryParse(state.pathParameters['id'] ?? '0') ?? 0,
                ),
              ),
              GoRoute(
                path: '/leaderboard',
                builder: (_, _) => const LeaderboardScreen(),
              ),
              GoRoute(
                path: '/rewards',
                builder: (_, _) => const RewardsScreen(),
              ),
              GoRoute(
                path: '/profile',
                builder: (_, _) => const ProfileScreen(),
              ),
            ],
          ),
          GoRoute(path: '/map-demo', builder: (_, _) => const MapDemoScreen()),
          GoRoute(
            path: '/impact',
            builder: (_, _) => const CityImpactScreen(),
          ),
          GoRoute(
            path: '/plan/new',
            builder: (_, _) => const PlanCommuteScreen(),
          ),
          GoRoute(
            path: '/plan/:id/matches',
            builder: (_, state) => MatchesScreen(
              planId: int.tryParse(state.pathParameters['id'] ?? '1') ?? 1,
              role: (state.extra as PlanRole?) ?? PlanRole.seeking,
            ),
          ),
          GoRoute(
            path: '/crew/:id',
            builder: (_, state) => CrewScreen(
              crewId: int.tryParse(state.pathParameters['id'] ?? '1') ?? 1,
            ),
          ),
          GoRoute(
            path: '/ride/:id/done',
            builder: (_, state) => RideCompleteScreen(
              rideId: int.tryParse(state.pathParameters['id'] ?? '0') ?? 0,
              summary: state.extra as RideSummary?,
            ),
          ),
          GoRoute(
            path: '/ride/:id/backup',
            builder: (_, state) => BackupMatchesScreen(
              rideId: int.tryParse(state.pathParameters['id'] ?? '0') ?? 0,
              initialResult: state.extra as BackupCancelResult?,
            ),
          ),
          GoRoute(
            path: '/split/:id',
            builder: (_, state) => SplitUpiScreen(
              splitId: int.tryParse(state.pathParameters['id'] ?? '501') ?? 501,
            ),
          ),
          GoRoute(
            path: '/payments',
            builder: (_, _) => const PaymentsScreen(),
          ),
          GoRoute(
            path: '/requests',
            builder: (_, _) => const RequestsScreen(),
          ),
          GoRoute(
            path: '/org/:id',
            builder: (_, state) => OrgScreen(
              orgId: int.tryParse(state.pathParameters['id'] ?? '1') ?? 1,
            ),
          ),
          GoRoute(
            path: '/live',
            builder: (_, _) => const LiveScreen(),
          ),
          GoRoute(
            path: '/schedule',
            builder: (_, _) => const ScheduleScreen(),
          ),
          GoRoute(
            path: '/safety',
            builder: (_, state) =>
                SafetyScreen(tripKey: state.uri.queryParameters['trip']),
          ),
          GoRoute(
            path: '/voice',
            builder: (_, _) => const VoiceAssistantScreen(),
          ),
          GoRoute(
            path: '/invite',
            builder: (_, _) => const InviteScreen(),
          ),
          GoRoute(
            path: '/admin',
            builder: (_, _) => const AdminScreen(),
          ),
        ],
      ),
    ],
  );
});
