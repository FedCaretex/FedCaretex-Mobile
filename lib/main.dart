import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/api_config.dart';
import 'core/constants/app_colors.dart';
import 'features/auth/auth_provider.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/onboarding_screen.dart';
import 'features/main_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ApiConfig.init();
  final prefs = await SharedPreferences.getInstance();
  final seenOnboarding = prefs.getBool(OnboardingScreen.prefKey) ?? false;
  runApp(ProviderScope(child: FedCaretexApp(seenOnboarding: seenOnboarding)));
}

class FedCaretexApp extends ConsumerStatefulWidget {
  final bool seenOnboarding;

  const FedCaretexApp({super.key, required this.seenOnboarding});

  @override
  ConsumerState<FedCaretexApp> createState() => _FedCaretexAppState();
}

class _FedCaretexAppState extends ConsumerState<FedCaretexApp> {
  late bool _seenOnboarding = widget.seenOnboarding;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authProvider);

    Widget home;
    if (session != null) {
      home = const MainScreen();
    } else if (!_seenOnboarding) {
      home = OnboardingScreen(
        onFinished: () => setState(() => _seenOnboarding = true),
      );
    } else {
      home = const LoginScreen();
    }

    return MaterialApp(
      title: 'FedCaretex AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.canvas,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.obsidian,
          primary: AppColors.obsidian,
          surface: AppColors.canvas,
        ),
        textTheme: GoogleFonts.interTextTheme(),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: AppColors.obsidian,
          contentTextStyle: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      home: home,
    );
  }
}
