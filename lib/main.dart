import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'core/widgets/main_shell.dart';
import 'features/halaqa/presentation/first_halaqa_setup_screen.dart';
import 'features/halaqa/presentation/halaqa_providers.dart';
import 'features/splash/presentation/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: HasadApp()));
}

class HasadApp extends ConsumerWidget {
  const HasadApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final halaqatAsync = ref.watch(halaqatStreamProvider);

    return MaterialApp(
      title: 'حصاد',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: SplashScreen(
        nextScreenBuilder: (_) => _HomeGate(halaqatAsync: halaqatAsync),
      ),
    );
  }
}

class _HomeGate extends ConsumerWidget {
  const _HomeGate({required this.halaqatAsync});

  final AsyncValue<List<dynamic>> halaqatAsync;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentHalaqatAsync = ref.watch(halaqatStreamProvider);
    return currentHalaqatAsync.when(
      data: (halaqat) {
        if (halaqat.isEmpty) {
          return const FirstHalaqaSetupScreen();
        }
        return const MainShell();
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Scaffold(
        body: Center(child: Text('حدث خطأ في تحميل البيانات: $err')),
      ),
    );
  }
}
