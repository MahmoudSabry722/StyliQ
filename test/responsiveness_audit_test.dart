import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:styliq/core/locale/locale_cubit.dart';
import 'package:styliq/core/theme/app_theme.dart';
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    registerProfileScreenFactory(() => const ProfileScreen());
  });

  testWidgets(
      'All 32 screens render without layout/overflow errors across compact & standard viewports in EN and AR',
      (tester) async {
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

    final sizes = [
      ('320x568', const Size(320, 568)),
      ('320x2600', const Size(320, 2600)),
      ('360x640', const Size(360, 640)),
      ('360x2600', const Size(360, 2600)),
      ('412x915', const Size(412, 915)),
    ];

    final failures = <String>[];
    final originalOnError = FlutterError.onError;

    for (final (sizeLabel, size) in sizes) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      for (final isArabic in [false, true]) {
        for (final (name, builder) in screenFactories) {
          final errors = <String>[];
          FlutterError.onError = (details) {
            errors.add(details.exceptionAsString().split('\n').first);
          };

          SharedPreferences.setMockInitialValues({});
          final prefs = await SharedPreferences.getInstance();

          await tester.pumpWidget(
            MultiBlocProvider(
              key: ValueKey('$sizeLabel-$isArabic-$name'),
              providers: [
                BlocProvider(
                    create: (_) => LocaleCubit(prefs)..setArabic(isArabic)),
                BlocProvider(
                    create: (_) => ThemeCubit(prefs)
                      ..setThemeId(StyliQThemeId.minimalBeige)),
                BlocProvider(create: (_) => AuthCubit(MockAuthRepository())),
              ],
              child: Builder(
                builder: (context) => MaterialApp(
                  theme: AppTheme.build(StyliQThemeId.minimalBeige),
                  locale: isArabic ? const Locale('ar') : const Locale('en'),
                  supportedLocales: const [Locale('en'), Locale('ar')],
                  localizationsDelegates: const [
                    GlobalMaterialLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                  ],
                  builder: (context, child) => Directionality(
                    textDirection:
                        isArabic ? TextDirection.rtl : TextDirection.ltr,
                    child: child!,
                  ),
                  home: builder(),
                ),
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));

          if (name == 'OnboardingScreen') {
            for (final p in [1, 2]) {
              final pv = find.byType(PageView);
              if (pv.evaluate().isNotEmpty) {
                await tester.drag(pv, const Offset(-300, 0), warnIfMissed: false);
                await tester.pump();
                await tester.pump(const Duration(milliseconds: 350));
                if (errors.isNotEmpty) {
                  failures.add(
                      '[$sizeLabel ${isArabic ? "AR" : "EN"}] $name(page$p) => ${errors.last}');
                  errors.clear();
                }
              }
            }
          }

          if (errors.isNotEmpty) {
            for (final e in errors.toSet()) {
              failures.add('[$sizeLabel ${isArabic ? "AR" : "EN"}] $name => $e');
            }
          }
        }
      }
    }

    FlutterError.onError = originalOnError;
    tester.view.resetPhysicalSize();

    if (failures.isNotEmpty) {
      fail('Found ${failures.length} layout/overflow issues:\n${failures.join("\n")}');
    }
  });
}
