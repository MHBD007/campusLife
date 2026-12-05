import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/calendar/calendar_screen.dart';
import '../../features/courses/course_detail_screen.dart';
import '../../features/courses/courses_screen.dart';
import '../../features/data_management/data_management_screen.dart';
import '../../features/events/events_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/search/search_screen.dart';
import '../../features/semesters/semesters_screen.dart';
import '../../features/timetable/timetable_screen.dart';
import '../widgets/shell_scaffold.dart';

abstract final class Routes {
  static const home = '/';
  static const timetable = '/timetable';
  static const courses = '/courses';
  static const calendar = '/calendar';
  static const profile = '/profile';
  static const notifications = '/notifications';
  static const semesters = '/semesters';
  static const data = '/data';
  static const search = '/search';
  static const events = '/events';

  static String course(int id) => '$courses/$id';
}

final routerProvider = Provider<GoRouter>((ref) {
  StatefulShellBranch branch(GoRoute route) =>
      StatefulShellBranch(routes: [route]);

  return GoRouter(
    initialLocation: Routes.home,
    routes: [
      // The five bottom navigation tabs keep their own state.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => ShellScaffold(shell: shell),
        branches: [
          branch(
            GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen()),
          ),
          branch(
            GoRoute(
              path: Routes.timetable,
              builder: (_, _) => const TimetableScreen(),
            ),
          ),
          branch(
            GoRoute(
              path: Routes.courses,
              builder: (_, _) => const CoursesScreen(),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (_, state) => CourseDetailScreen(
                    courseId: int.tryParse(state.pathParameters['id']!) ?? 0,
                  ),
                ),
              ],
            ),
          ),
          branch(
            GoRoute(
              path: Routes.calendar,
              builder: (_, _) => const CalendarScreen(),
            ),
          ),
          branch(
            GoRoute(
              path: Routes.profile,
              builder: (_, _) => const ProfileScreen(),
            ),
          ),
        ],
      ),
      GoRoute(
        path: Routes.notifications,
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(
        path: Routes.semesters,
        builder: (_, _) => const SemestersScreen(),
      ),
      GoRoute(
        path: Routes.data,
        builder: (_, _) => const DataManagementScreen(),
      ),
      GoRoute(path: Routes.search, builder: (_, _) => const SearchScreen()),
      GoRoute(path: Routes.events, builder: (_, _) => const EventsScreen()),
    ],
  );
});
