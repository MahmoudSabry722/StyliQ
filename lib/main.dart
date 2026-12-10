import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/data/preferences_repository.dart';
import 'core/database/app_database.dart';
import 'core/locale/locale_cubit.dart';
import 'core/storage/local_image_storage.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'core/widgets/styliq_widgets.dart';
import 'features/ai/data/ai_service.dart';
import 'features/auth/cubit/auth_cubit.dart';
import 'features/auth/data/firebase_auth_repository.dart';
import 'features/auth/screens/auth_welcome_screen.dart';
import 'features/auth/screens/create_account_screen.dart';
import 'features/auth/screens/email_verification_screen.dart';
import 'features/auth/screens/forgot_password_screen.dart';
import 'features/auth/screens/guest_mode_screen.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/entry/screens/onboarding_screen.dart';
import 'features/entry/screens/splash_screen.dart';
import 'features/entry/screens/welcome_screen.dart';
import 'features/home/screens/home_screen.dart';
import 'features/notifications/cubit/notifications_cubit.dart';
import 'features/notifications/data/notifications_repository.dart';
import 'features/profile/cubit/profile_cubit.dart';
import 'features/profile/data/profile_repository.dart';
import 'features/profile/screens/profile_screen.dart';
import 'features/profile/screens/style_onboarding_screen.dart';
import 'features/stylist/cubit/stylist_cubit.dart';
import 'features/wardrobe/cubit/wardrobe_cubit.dart';
import 'features/wardrobe/data/wardrobe_repository.dart';
import 'features/weather/cubit/weather_cubit.dart';
import 'features/weather/data/weather_repository.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Only read SharedPreferences before the first frame so Theme & Locale are
  // ready synchronously, while SQLite & media storage initialize asynchronously
  // after runApp() renders the splash screen immediately.
  final prefs = await SharedPreferences.getInstance();
  registerProfileScreenFactory(() => const ProfileScreen());
  // A signed-in account keeps its session across restarts. Bind it before the
  // first profile load so the right account's wardrobe opens.
  await FirebaseAuthRepository().restoreSession();
  runApp(StyliQApp(prefs: prefs));
}

class StyliQApp extends StatelessWidget {
  const StyliQApp({
    super.key,
    required this.prefs,
    this.database,
    this.imageStorage,
    this.initialTheme,
    this.initialArabic,
    this.initialProfileState,
    this.initialWardrobeState,
    this.initialNotificationsState,
    this.aiService,
  });

  final SharedPreferences prefs;
  final AppDatabase? database;
  final LocalImageStorage? imageStorage;
  final StyliQThemeId? initialTheme;
  final bool? initialArabic;
  final ProfileState? initialProfileState;
  final WardrobeState? initialWardrobeState;
  final NotificationsState? initialNotificationsState;

  /// Injectable for tests; the default talks to the real AI backend.
  final AiService? aiService;

  @override
  Widget build(BuildContext context) {
    final db = database ?? AppDatabase.instance;
    final storage = imageStorage ?? LocalImageStorage.instance;
    // Warm up image storage directories asynchronously without blocking UI.
    unawaited(storage.init());
    final prefsRepo = PreferencesRepository(
      database: db,
      sharedPreferences: prefs,
    );
    final profileRepo = ProfileRepository(database: db, imageStorage: storage);
    final wardrobeRepo = WardrobeRepository(
      database: db,
      imageStorage: storage,
    );
    final notificationsRepo = NotificationsRepository(database: db);
    final ai = aiService ?? AiService();

    return RepositoryProvider<AiService>.value(
      value: ai,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => LocaleCubit(
              prefs,
              prefsRepo: prefsRepo,
              initialArabic: initialArabic,
            ),
          ),
          BlocProvider(
            create: (_) => ThemeCubit(
              prefs,
              prefsRepo: prefsRepo,
              initialTheme: initialTheme,
            ),
          ),
          BlocProvider(
            create: (_) => AuthCubit(
              FirebaseAuthRepository(profileRepository: profileRepo),
            ),
          ),
          BlocProvider(create: (_) => WeatherCubit(WeatherRepository())),
          BlocProvider(
            create: (_) {
              final cubit = ProfileCubit(
                profileRepo,
                initialState: initialProfileState,
              );
              if (initialProfileState == null) {
                cubit.load();
              }
              return cubit;
            },
          ),
          BlocProvider(
            create: (_) {
              final cubit = WardrobeCubit(
                wardrobeRepo,
                preferencesRepo: prefsRepo,
                initialState: initialWardrobeState,
              );
              if (initialWardrobeState == null) {
                cubit.load();
              }
              return cubit;
            },
          ),
          BlocProvider(
            create: (_) {
              final cubit = NotificationsCubit(
                notificationsRepo,
                initialState: initialNotificationsState,
              );
              if (initialNotificationsState == null) {
                cubit.load();
              }
              return cubit;
            },
          ),
          BlocProvider(create: (_) => StylistCubit(ai: ai)),
        ],
        child: const _AppView(),
      ),
    );
  }
}

class _AppView extends StatefulWidget {
  const _AppView();

  @override
  State<_AppView> createState() => _AppViewState();
}

class _AppViewState extends State<_AppView> {
  // Stable key: Navigator is never recreated on theme/locale change.
  final _navKey = GlobalKey<NavigatorState>();

  /// City the weather cubit was last asked about.
  String? _weatherCity;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<LocaleCubit>().state;
    final themeId = context.watch<ThemeCubit>().state;
    final profileState = context.watch<ProfileCubit>().state;
    final theme = AppTheme.build(themeId);

    // Live weather follows the city on the signed-in profile (or falls back
    // to a default city when none is configured yet).
    final city = profileState.profile.city.trim();
    final effectiveCity = city.isNotEmpty ? city : WeatherCubit.defaultCity;
    if (profileState.status == ProfileStatus.ready &&
        effectiveCity != _weatherCity) {
      _weatherCity = effectiveCity;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<WeatherCubit>().load(effectiveCity);
      });
    }

    return MaterialApp(
      title: 'StyliQ',
      debugShowCheckedModeBanner: false,
      navigatorKey: _navKey,
      theme: theme,
      locale: isArabic ? const Locale('ar') : const Locale('en'),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // Directionality wraps every route automatically.
      builder: (context, child) => Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: child!,
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/welcome': (_) => const WelcomeScreen(),
        '/onboarding': (_) => const OnboardingScreen(),
        '/auth-welcome': (_) => const AuthWelcomeScreen(),
        '/create-account': (_) => const CreateAccountScreen(),
        '/login': (_) => const LoginScreen(),
        '/guest': (_) => const GuestModeScreen(),
        '/verify-email': (_) => const EmailVerificationScreen(),
        '/forgot-password': (_) => const ForgotPasswordScreen(),
        '/style-onboarding': (_) => const StyleOnboardingScreen(),
        '/home': (_) => const HomeScreen(),
      },
    );
  }
}
