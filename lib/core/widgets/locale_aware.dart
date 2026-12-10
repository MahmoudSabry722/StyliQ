import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../locale/locale_cubit.dart';

/// Wraps any screen so it rebuilds when the locale toggles.
/// Usage: wrap the Scaffold with LocaleAware(child: Scaffold(...))
/// OR simply use this as the return value of build().
class LocaleAware extends StatelessWidget {
  const LocaleAware({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Watching the cubit here makes the entire subtree rebuild on toggle.
    context.watch<LocaleCubit>();
    return child;
  }
}
