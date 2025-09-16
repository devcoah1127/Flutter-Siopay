import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:siopay/common.dart';
import 'package:siopay/pages/auth/landing_page.dart';
import 'package:siopay/pages/auth/login_page.dart';
import 'package:siopay/res/app_theme.dart';
import 'package:siopay/res/hive_keys.dart';
import 'package:siopay/res/strings.dart';
import 'package:siopay/services/auth_service.dart';
import 'package:siopay/services/beneficiaries_service.dart';
import 'package:siopay/services/transfer_service.dart';
import 'package:siopay/services/user_service.dart';
import 'package:siopay/services/verification_service.dart';
import 'package:siopay/services/localization_service.dart';
import 'package:siopay/l10n/app_localizations.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Initialize Hive first
  await initHive();

  // Initialize services after Hive is ready
  await initServices();

  // Wait a bit to ensure all services are properly initialized
  await Future.delayed(const Duration(milliseconds: 100));

  // Check auth token only after everything is initialized
  try {
    if ((await auth.authToken()) != "") {
      await userService.initUserDetails();
    }
  } catch (e) {
    // If there's an error, continue without crashing
    print('Error checking auth token: $e');
  }

  Stripe.publishableKey = Strings.stripeKeyTest;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => GetIt.instance<LocalizationService>(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, __) => Consumer<LocalizationService>(
        builder: (context, localizationService, child) {
          print(
              'MyApp: Rebuilding with locale: ${localizationService.currentLocale}');
          return MaterialApp(
            key: ValueKey(localizationService.currentLocale.languageCode),
            title: 'Siopay',
            navigatorKey: navigatorKey,
            locale: localizationService.currentLocale,
            supportedLocales: LocalizationService.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: ThemeData(
              colorScheme:
                  ColorScheme.fromSeed(seedColor: const Color(0xFF1D3D79)),
              useMaterial3: true,
            ),
            debugShowCheckedModeBanner: false,
            home: auth.token == "" ? const LandingPage() : const LoginPage(),
          );
        },
      ),
    );
  }
}

Future<void> initServices() async {
  GetIt getIt = GetIt.instance;

  // services
  getIt.registerSingleton<AppTheme>(AppTheme());
  getIt.registerSingleton<AuthService>(AuthService());
  getIt.registerSingleton<UserService>(UserService());
  getIt.registerSingleton<TransferService>(TransferService());
  getIt.registerSingleton<BeneficiariesService>(BeneficiariesService());
  getIt.registerSingleton<DSVerificationService>(DSVerificationService());
  getIt.registerSingleton<LocalizationService>(LocalizationService());
}

Future<dynamic> initHive() async {
  await Hive.initFlutter();

  // Open all required Hive boxes
  await Hive.openBox(HiveKeys.settings);
  await Hive.openBox(HiveKeys.prefs);
  await Hive.openBox(HiveKeys.cache);

  // Verify all boxes are open
  if (!Hive.isBoxOpen(HiveKeys.settings) ||
      !Hive.isBoxOpen(HiveKeys.prefs) ||
      !Hive.isBoxOpen(HiveKeys.cache)) {
    throw Exception('Failed to initialize Hive boxes');
  }

  return null;
}
