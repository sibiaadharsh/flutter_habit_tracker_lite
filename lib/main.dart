import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'app/router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart';
import 'core/theme/theme_provider.dart';
import 'core/db/hive/hive_service.dart';
import 'core/notifications/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.initAndOpen();
  await NotificationService.init();
  await NotificationService.scheduleDaily8pmReminder();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const ProviderScope(child: MainApp()));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final GoRouter router = createRouter();
    return Consumer(builder: (context, ref, _) {
      final mode = ref.watch(themeModeProvider);
      final baseText = GoogleFonts.poppinsTextTheme();
      final light = ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.green,
        brightness: Brightness.light,
        textTheme: baseText,
      );
      final dark = ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.green,
        brightness: Brightness.dark,
        textTheme: baseText,
      );
      return MaterialApp.router(
        title: 'Habit Wallet Lite',
        routerConfig: router,
        theme: light,
        darkTheme: dark,
        themeMode: mode,
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en')],
      );
    });
  }
}
