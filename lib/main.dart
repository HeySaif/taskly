import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_router.dart';
import 'core/app_theme.dart';
import 'data/fake_repository.dart';
import 'data/taskly_repository.dart';
import 'state/customer_controller.dart';
import 'state/session_controller.dart';
import 'state/worker_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ------------------------------------------------------------------
  // THE ONE LINE THAT CHANGES WHEN THE BACKEND IS READY:
  //
  //   await Supabase.initialize(url: '...', anonKey: '...');
  //   final TasklyRepository repo = SupabaseRepository();
  //
  // For now we use the fake in-memory backend.
  // Use startAs: 'worker' to open the app on the worker screens.
  // ------------------------------------------------------------------
  final TasklyRepository repo = FakeTasklyRepository(startAs: 'customer');

  runApp(TasklyApp(repo: repo));
}

class TasklyApp extends StatelessWidget {
  const TasklyApp({super.key, required this.repo});
  final TasklyRepository repo;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SessionController(repo)..load()),
        ChangeNotifierProvider(create: (_) => CustomerController(repo)),
        ChangeNotifierProvider(create: (_) => WorkerController(repo)),
      ],
      child: const _AppShell(),
    );
  }
}

class _AppShell extends StatelessWidget {
  const _AppShell();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Taskly',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      // Urdu flips the whole app to right-to-left automatically.
      builder: (context, child) {
        final isUr = context.watch<SessionController>().isUr;
        return Directionality(
          textDirection: isUr ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        );
      },
      home: const RootGate(),
      onGenerateRoute: onGenerateRoute,
    );
  }
}
