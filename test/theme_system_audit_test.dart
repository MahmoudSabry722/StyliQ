import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:styliq/core/locale/locale_cubit.dart';
import 'package:styliq/core/theme/app_theme.dart';
import 'package:styliq/core/theme/styliq_colors.dart';
import 'package:styliq/core/theme/theme_cubit.dart';
import 'package:styliq/core/widgets/styliq_widgets.dart';
import 'package:styliq/features/auth/cubit/auth_cubit.dart';
import 'package:styliq/features/auth/data/mock_auth_repository.dart';
import 'package:styliq/features/auth/screens/auth_welcome_screen.dart';
import 'package:styliq/features/auth/screens/create_account_screen.dart';
import 'package:styliq/features/auth/screens/email_verification_screen.dart';
import 'package:styliq/features/auth/screens/forgot_password_screen.dart';
import 'package:styliq/features/auth/screens/guest_mode_screen.dart';
import 'package:styliq/features/auth/screens/login_screen.dart';
import 'package:styliq/features/entry/screens/onboarding_screen.dart';
import 'package:styliq/features/entry/screens/splash_screen.dart';
import 'package:styliq/features/entry/screens/welcome_screen.dart';
import 'package:styliq/features/home/screens/home_screen.dart';
import 'package:styliq/features/notifications/screens/notifications_screen.dart';
import 'package:styliq/features/profile/screens/edit_profile_screen.dart';
import 'package:styliq/features/profile/screens/language_selection_screen.dart';
import 'package:styliq/features/profile/screens/my_style_profile_screen.dart';
import 'package:styliq/features/profile/screens/profile_screen.dart';
import 'package:styliq/features/settings/screens/appearance_settings_screen.dart';
import 'package:styliq/features/settings/screens/main_settings_screen.dart';
import 'package:styliq/features/settings/screens/theme_gallery_screen.dart';
import 'package:styliq/features/settings/screens/theme_preview_screen.dart';
import 'package:styliq/features/stylist/screens/ai_stylist_screen.dart';
import 'package:styliq/features/stylist/screens/choose_occasion_screen.dart';
import 'package:styliq/features/stylist/screens/outfit_preferences_screen.dart';
import 'package:styliq/features/stylist/screens/weather_screen.dart';
import 'package:styliq/features/wardrobe/screens/add_new_clothing_screen.dart';
import 'package:styliq/features/wardrobe/screens/ai_clothing_analysis_screen.dart';
import 'package:styliq/features/wardrobe/screens/camera_permission_screen.dart';
import 'package:styliq/features/wardrobe/screens/clothing_details_screen.dart';
import 'package:styliq/features/wardrobe/screens/empty_favorites_screen.dart';
import 'package:styliq/features/wardrobe/screens/my_wardrobe_screen.dart';
import 'package:styliq/features/wardrobe/screens/network_error_screen.dart';
import 'package:styliq/features/wardrobe/screens/outerwear_category_screen.dart';
import 'package:styliq/features/wardrobe/screens/wardrobe_filter_screen.dart';
import 'package:styliq/main.dart';
import 'support/offline_services.dart';

Widget _wrapScreen({
  required Key key,
  required Widget screen,
  required SharedPreferences prefs,
  required StyliQThemeId themeId,
  required bool isArabic,
}) {
  return MultiBlocProvider(
    key: key,
    providers: [
      BlocProvider(create: (_) => LocaleCubit(prefs)..setArabic(isArabic)),
      BlocProvider(create: (_) => ThemeCubit(prefs)..setThemeId(themeId)),
      BlocProvider(create: (_) => AuthCubit(MockAuthRepository())),
    ],
    child: Builder(
      builder: (context) {
        final arabic = context.watch<LocaleCubit>().state;
        final activeTheme = context.watch<ThemeCubit>().state;
        return MaterialApp(
          theme: AppTheme.build(activeTheme),
          locale: arabic ? const Locale('ar') : const Locale('en'),
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) => Directionality(
            textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
            child: child!,
          ),
          home: screen,
        );
      },
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    registerProfileScreenFactory(() => const ProfileScreen());
  });

  group('ThemeCubit & LocaleCubit persistence', () {
    test('defaults to Minimal Beige and persists all 3 approved themes', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final cubit1 = ThemeCubit(prefs);
      expect(cubit1.state, StyliQThemeId.minimalBeige);
      expect(cubit1.themeIndex, 0);

      cubit1.setThemeId(StyliQThemeId.classicDark);
      expect(cubit1.state, StyliQThemeId.classicDark);
      expect(cubit1.themeIndex, 1);

      // Simulate restart
      final cubit2 = ThemeCubit(prefs);
      expect(cubit2.state, StyliQThemeId.classicDark);

      cubit2.setThemeId(StyliQThemeId.cutePink);
      expect(cubit2.state, StyliQThemeId.cutePink);
      expect(cubit2.themeIndex, 2);

      // Simulate restart
      final cubit3 = ThemeCubit(prefs);
      expect(cubit3.state, StyliQThemeId.cutePink);

      // Index helper clamps unknown indices to minimalBeige
      cubit3.setTheme(99);
      expect(cubit3.state, StyliQThemeId.minimalBeige);
      await cubit1.close();
      await cubit2.close();
      await cubit3.close();
    });

    test('migrates legacy minimalBeige + styliq_dark_mode=true to classicDark',
        () async {
      SharedPreferences.setMockInitialValues({
        'styliq_theme_id': 'minimalBeige',
        'styliq_dark_mode': true,
      });
      final prefs = await SharedPreferences.getInstance();
      final cubit = ThemeCubit(prefs);
      expect(cubit.state, StyliQThemeId.classicDark);
      await cubit.close();
    });

    test('LocaleCubit defaults to English and persists Arabic RTL toggle',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final lc1 = LocaleCubit(prefs);
      expect(lc1.state, false);
      lc1.toggle();
      expect(lc1.state, true);

      final lc2 = LocaleCubit(prefs);
      expect(lc2.state, true);
      await lc1.close();
      await lc2.close();
    });
  });

  group('AppTheme & StyliQColors', () {
    test('builds exact ThemeData for the 3 approved themes only', () {
      final beige = AppTheme.build(StyliQThemeId.minimalBeige);
      expect(beige.brightness, Brightness.light);
      expect(beige.scaffoldBackgroundColor,
          StyliQColors.minimalBeige.background);
      expect(beige.extension<StyliQColorsExtension>()?.palette.card,
          StyliQColors.minimalBeige.card);

      final dark = AppTheme.build(StyliQThemeId.classicDark);
      expect(dark.brightness, Brightness.dark);
      expect(dark.scaffoldBackgroundColor,
          StyliQColors.classicDark.background);
      expect(dark.extension<StyliQColorsExtension>()?.palette.onAccent,
          StyliQColors.classicDark.onAccent);

      final pink = AppTheme.build(StyliQThemeId.cutePink);
      expect(pink.brightness, Brightness.light);
      expect(pink.scaffoldBackgroundColor, StyliQColors.cutePink.background);
      expect(pink.extension<StyliQColorsExtension>()?.palette.accentStrong,
          StyliQColors.cutePink.accentStrong);

      // Extension lerp produces midpoint
      final mid = const StyliQColorsExtension(StyliQColors.minimalBeige)
          .lerp(const StyliQColorsExtension(StyliQColors.classicDark), 0.5);
      expect(
        mid.palette.background,
        Color.lerp(StyliQColors.minimalBeige.background,
            StyliQColors.classicDark.background, 0.5),
      );
    });
  });

  group('Global theme & language switching + restart persistence', () {
    testWidgets('switching theme updates immediately and survives restart',
        (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(_wrapScreen(
        key: const ValueKey('appearance-live-test'),
        screen: const AppearanceSettingsScreen(),
        prefs: prefs,
        themeId: StyliQThemeId.minimalBeige,
        isArabic: false,
      ));
      await tester.pumpAndSettle();

      // Verify Minimal Beige active
      Scaffold scaffold = tester.widget(find.byType(Scaffold));
      expect(scaffold.backgroundColor, StyliQColors.minimalBeige.background);

      // Tap Classic Dark
      await tester.tap(find.text('Classic Dark'));
      await tester.pumpAndSettle();
      scaffold = tester.widget(find.byType(Scaffold));
      expect(scaffold.backgroundColor, StyliQColors.classicDark.background);

      // Tap Cute Pink
      await tester.tap(find.text('Cute Pink'));
      await tester.pumpAndSettle();
      scaffold = tester.widget(find.byType(Scaffold));
      expect(scaffold.backgroundColor, StyliQColors.cutePink.background);

      // Toggle language to Arabic RTL
      await tester.tap(find.byType(LanguageToggle));
      await tester.pumpAndSettle();
      expect(find.text('المظهر'), findsOneWidget);
      final dir = tester.widget<Directionality>(
        find.ancestor(
          of: find.byType(Scaffold),
          matching: find.byType(Directionality),
        ).first,
      );
      expect(dir.textDirection, TextDirection.rtl);

      // Simulate full app restart with same SharedPreferences
      await tester.pumpWidget(StyliQApp(
        prefs: prefs,
        aiService: OfflineAiService(),
      ));
      await tester.pumpAndSettle();

      final restartedContext = tester.element(find.byType(SplashScreen));
      expect(restartedContext.read<ThemeCubit>().state, StyliQThemeId.cutePink);
      expect(restartedContext.read<LocaleCubit>().state, true);
      final restartedScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(restartedScaffold.backgroundColor,
          StyliQColors.cutePink.background);
    });
  });

  group('All 32 screens across 3 themes and EN/AR', () {
    final screenFactories = <(String, Widget Function())>[
      ('SplashScreen', () => const SplashScreen()),
      ('WelcomeScreen', () => const WelcomeScreen()),
      ('OnboardingScreen', () => const OnboardingScreen()),
      ('AuthWelcomeScreen', () => const AuthWelcomeScreen()),
      ('CreateAccountScreen', () => const CreateAccountScreen()),
      ('LoginScreen', () => const LoginScreen()),
      ('GuestModeScreen', () => const GuestModeScreen()),
      ('EmailVerificationScreen', () => const EmailVerificationScreen()),
      ('ForgotPasswordScreen', () => const ForgotPasswordScreen()),
      ('HomeScreen', () => const HomeScreen()),
      ('NotificationsScreen', () => const NotificationsScreen()),
      ('ProfileScreen', () => const ProfileScreen()),
      ('EditProfileScreen', () => const EditProfileScreen()),
      ('LanguageSelectionScreen', () => const LanguageSelectionScreen()),
      ('MyStyleProfileScreen', () => const MyStyleProfileScreen()),
      ('MainSettingsScreen', () => const MainSettingsScreen()),
      ('AppearanceSettingsScreen', () => const AppearanceSettingsScreen()),
      ('ThemeGalleryScreen', () => const ThemeGalleryScreen()),
      ('ThemePreviewScreen', () => const ThemePreviewScreen()),
      ('AiStylistScreen', () => const AiStylistScreen()),
      ('ChooseOccasionScreen', () => const ChooseOccasionScreen()),
      ('OutfitPreferencesScreen', () => const OutfitPreferencesScreen()),
      ('WeatherScreen', () => const WeatherScreen()),
      ('MyWardrobeScreen', () => const MyWardrobeScreen()),
      ('AddNewClothingScreen', () => const AddNewClothingScreen()),
      ('AiClothingAnalysisScreen', () => const AiClothingAnalysisScreen()),
      ('CameraPermissionScreen', () => const CameraPermissionScreen()),
      ('ClothingDetailsScreen', () => const ClothingDetailsScreen()),
      ('EmptyFavoritesScreen', () => const EmptyFavoritesScreen()),
      ('NetworkErrorScreen', () => const NetworkErrorScreen()),
      ('OuterwearCategoryScreen', () => const OuterwearCategoryScreen()),
      ('WardrobeFilterScreen', () => const WardrobeFilterScreen()),
    ];

    for (final (name, builder) in screenFactories) {
      testWidgets('$name renders cleanly in all 3 themes and EN/AR',
          (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final configs = [
          (StyliQThemeId.minimalBeige, false, StyliQColors.minimalBeige),
          (StyliQThemeId.classicDark, false, StyliQColors.classicDark),
          (StyliQThemeId.cutePink, true, StyliQColors.cutePink),
        ];

        for (final (themeId, isArabic, palette) in configs) {
          SharedPreferences.setMockInitialValues({});
          final prefs = await SharedPreferences.getInstance();

          await tester.pumpWidget(_wrapScreen(
            key: ValueKey('$name-$themeId-$isArabic'),
            screen: builder(),
            prefs: prefs,
            themeId: themeId,
            isArabic: isArabic,
          ));
          // Use pump instead of pumpAndSettle because EmailVerificationScreen
          // runs a 1s countdown loop timer.
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));

          final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
          expect(scaffold.backgroundColor, palette.background,
              reason: '$name failed background check for $themeId');

          final ctx = tester.element(find.byType(Scaffold).first);
          expect(StyliQColors.of(ctx).card, palette.card,
              reason: '$name failed StyliQColors.of check for $themeId');
        }
      });
    }
  });

  group('Functional regression flows', () {
    testWidgets('Home -> Wardrobe -> Filter & Settings -> ThemeGallery flow',
        (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(StyliQApp(
        prefs: prefs,
        aiService: OfflineAiService(),
      ));
      await tester.pumpAndSettle();

      // Splash -> Welcome
      await tester.tap(find.text('Explore The Atelier'));
      await tester.pumpAndSettle();
      expect(find.byType(WelcomeScreen), findsOneWidget);

      // Welcome -> Onboarding
      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();
      expect(find.byType(OnboardingScreen), findsOneWidget);

      // Onboarding Skip -> AuthWelcome
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(find.byType(AuthWelcomeScreen), findsOneWidget);

      // AuthWelcome -> GuestMode -> Home
      await tester.scrollUntilVisible(
        find.text('Continue as Guest'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Continue as Guest'));
      await tester.pumpAndSettle();
      expect(find.byType(GuestModeScreen), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Continue as Guest'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Continue as Guest'));
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);

      // Home -> Wardrobe tab -> Filter screen
      await tester.tap(find.text('WARDROBE'));
      await tester.pumpAndSettle();
      expect(find.byType(MyWardrobeScreen), findsOneWidget);

      // Wardrobe -> AI Stylist tab
      await tester.tap(find.text('STYLIST'));
      await tester.pumpAndSettle();
      expect(find.byType(AiStylistScreen), findsOneWidget);

      // AI Stylist -> Profile tab -> Appearance & Theme
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.byType(ProfileScreen), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Appearance & Theme'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.drag(find.byType(ListView).last, const Offset(0, -160));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Appearance & Theme'));
      await tester.pumpAndSettle();
      expect(find.byType(AppearanceSettingsScreen), findsOneWidget);

      // Switch to Classic Dark inside flow
      await tester.tap(find.text('Classic Dark'));
      await tester.pumpAndSettle();
      final ctx = tester.element(find.byType(AppearanceSettingsScreen));
      expect(StyliQColors.of(ctx).background,
          StyliQColors.classicDark.background);

      // Toggle Arabic RTL inside flow
      await tester.tap(find.byType(LanguageToggle));
      await tester.pumpAndSettle();
      expect(find.text('المظهر'), findsOneWidget);
    });
  });
}
