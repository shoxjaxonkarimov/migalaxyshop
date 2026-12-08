import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'utils/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Prevent unhandled async SDK exceptions (such as Firestore Web Watch assertions)
  // from turning into a full-screen red error in production.
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('FlutterError: ${details.exceptionAsString()}');
  };
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    debugPrint('Unhandled async error: $error');
    return true;
  };

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Disable IndexedDB persistence on Web to avoid Firestore JS SDK 11.9.1 ca9/b815 state assertions.
  try {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: false,
    );
  } catch (_) {}

  runApp(const MiGalaxyShopApp());
}

class MiGalaxyShopApp extends StatelessWidget {
  final Widget? homeOverride;

  const MiGalaxyShopApp({super.key, this.homeOverride});

  @override
  Widget build(BuildContext context) {
    final baseTheme = ThemeData.dark(useMaterial3: true);
    return MaterialApp(
      title: 'MIGALAXYSHOP — Yangi Yil Barabani',
      debugShowCheckedModeBanner: false,
      theme: baseTheme.copyWith(
        scaffoldBackgroundColor: AppColors.bgDark,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primaryOrange,
          secondary: AppColors.accentGold,
          surface: AppColors.bgCard,
          error: AppColors.errorRed,
        ),
        textTheme:
            GoogleFonts.plusJakartaSansTextTheme(baseTheme.textTheme).apply(
          bodyColor: AppColors.textWhite,
          displayColor: AppColors.textWhite,
        ),
      ),
      home: homeOverride ?? const HomeScreen(),
    );
  }
}
