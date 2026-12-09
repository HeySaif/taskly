import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../screens/active_work_screen.dart';
import '../screens/chat_placeholder_screen.dart';
import '../screens/customer_home_screen.dart';
import '../screens/hiring_requests_screen.dart';
import '../screens/job_preview_screen.dart';
import '../screens/job_published_screen.dart';
import '../screens/post_job_screen.dart';
import '../screens/requests_screen.dart';
import '../screens/select_category_screen.dart';
import '../screens/work_progress_screen.dart';
import '../models/models.dart';
import '../state/load_status.dart';
import '../state/session_controller.dart';
import '../widgets/common.dart';
import 'app_theme.dart';
import 'l10n.dart';
import 'routes.dart';

/// Turns a route name into a screen.
/// Tab screens open instantly (no slide), pushed screens slide in.
Route<dynamic>? onGenerateRoute(RouteSettings settings) {
  Widget? page;
  var instant = false;

  switch (settings.name) {
    case AppRoutes.home:
      page = const CustomerHomeScreen();
      instant = true;
      break;
    case AppRoutes.categories:
      page = const SelectCategoryScreen();
      break;
    case AppRoutes.post:
      page = const PostJobScreen();
      break;
    case AppRoutes.preview:
      page = const JobPreviewScreen();
      break;
    case AppRoutes.published:
      page = const JobPublishedScreen();
      break;
    case AppRoutes.chat:
      page = const ChatPlaceholderScreen();
      break;
    case AppRoutes.requests:
      page = const RequestsScreen();
      instant = true;
      break;
    case AppRoutes.offers:
      page = const HiringRequestsScreen();
      instant = true;
      break;
    case AppRoutes.work:
      page = const ActiveWorkScreen();
      instant = true;
      break;
    case AppRoutes.progress:
      page = const WorkProgressScreen();
      break;
  }
  if (page == null) return null;
  final screen = page;

  if (instant) {
    return PageRouteBuilder<void>(
      settings: settings,
      pageBuilder: (_, __, ___) => screen,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    );
  }
  return MaterialPageRoute<void>(settings: settings, builder: (_) => screen);
}

/// The very first screen. It waits for the profile, then opens the
/// customer side or the worker side depending on the user's mode.
class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionController>();

    if (session.status == LoadStatus.error) {
      return TasklyScaffold(
        body: StatusView(status: LoadStatus.error, onRetry: session.load, builder: (_) => const SizedBox()),
      );
    }
    if (session.status != LoadStatus.ready) {
      return const Scaffold(
        backgroundColor: AppColors.cream,
        body: Center(child: CircularProgressIndicator(color: AppColors.orange)),
      );
    }
    return session.mode == UserRole.worker ? const RequestsScreen() : const CustomerHomeScreen();
  }
}
