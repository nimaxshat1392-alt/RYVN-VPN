import 'package:go_router/go_router.dart';
import '../presentation/screens/home_screen.dart';
import '../presentation/screens/settings_screen.dart';
import '../presentation/screens/server_manager_screen.dart';
import '../presentation/screens/traffic_details_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
    GoRoute(path: '/servers', builder: (_, __) => const ServerManagerScreen()),
    GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
    GoRoute(path: '/traffic', builder: (_, __) => const TrafficDetailsScreen()), // مسیر جدید
  ],
);
