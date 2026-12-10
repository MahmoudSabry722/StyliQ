import 'package:flutter/widgets.dart';

import '../../core/widgets/styliq_widgets.dart';
import '../notifications/cubit/notifications_cubit.dart';
import '../profile/cubit/profile_cubit.dart';
import '../stylist/cubit/stylist_cubit.dart';
import '../wardrobe/cubit/wardrobe_cubit.dart';

/// Reloads every account-scoped cubit so the next screen shows the account that
/// is bound right now.
///
/// The cubits keep the previous account's lists until they are reloaded, so this
/// runs after sign-in, after sign-out and after switching to guest mode.
Future<void> reloadAccountScopedData(BuildContext context) async {
  final profileCubit = maybeReadCubit<ProfileCubit>(context);
  final wardrobeCubit = maybeReadCubit<WardrobeCubit>(context);
  final notificationsCubit = maybeReadCubit<NotificationsCubit>(context);
  final stylistCubit = maybeReadCubit<StylistCubit>(context);

  stylistCubit?.reset();
  await profileCubit?.load(force: true);
  await wardrobeCubit?.load(force: true);
  await notificationsCubit?.load(force: true);
}

/// Runs after a successful sign-in or sign-up.
///
/// Data is scoped per account, so every user-scoped cubit is reloaded before
/// the next screen appears. A brand-new account goes through style onboarding
/// first; everyone else lands on Home.
Future<void> continueAfterAuth(BuildContext context) async {
  final navigator = Navigator.of(context);
  final profileCubit = maybeReadCubit<ProfileCubit>(context);

  await reloadAccountScopedData(context);

  final needsStyleOnboarding =
      profileCubit?.state.styleProfile.styleOnboardingCompleted == false;

  navigator.pushNamedAndRemoveUntil(
    needsStyleOnboarding ? '/style-onboarding' : '/home',
    (route) => false,
  );
}
