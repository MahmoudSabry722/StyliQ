import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/profile/cubit/profile_cubit.dart';
import '../theme/app_text_styles.dart';
import '../theme/styliq_colors.dart';
import '../locale/app_strings.dart';
import '../locale/locale_cubit.dart';
import 'styliq_image.dart';

/// Safely watches [T] if provided in the widget tree, returning null otherwise.
T? maybeWatchCubit<T extends StateStreamableSource<Object?>>(
    BuildContext context) {
  try {
    return context.watch<T>();
  } catch (_) {
    return null;
  }
}

/// Safely reads [T] if provided in the widget tree, returning null otherwise.
T? maybeReadCubit<T extends StateStreamableSource<Object?>>(
    BuildContext context) {
  try {
    return context.read<T>();
  } catch (_) {
    return null;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// All shared widgets read colours from [StyliQColors.of(context)] so they
// respond to theme changes immediately without any per-screen work.
// ─────────────────────────────────────────────────────────────────────────────

class StyliQLogo extends StatelessWidget {
  const StyliQLogo({super.key, this.size = 22, this.showWordmark = true});
  final double size;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final c = StyliQColors.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.dry_cleaning, size: size, color: c.textPrimary),
        if (showWordmark) ...[
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'STYLIQ',
              style: AppTextStyles.wordmark
                  .copyWith(fontSize: size * 0.9, color: c.textPrimary),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ],
    );
  }
}

class MonogramEmblem extends StatelessWidget {
  const MonogramEmblem(
      {super.key, this.diameter = 72, this.withSparkle = false});
  final double diameter;
  final bool withSparkle;

  @override
  Widget build(BuildContext context) {
    final c = StyliQColors.of(context);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: diameter,
          height: diameter,
          decoration: BoxDecoration(
              color: c.surface, shape: BoxShape.circle),
          child: Center(
            child: Icon(Icons.dry_cleaning,
                size: diameter * 0.5, color: c.textPrimary),
          ),
        ),
        if (withSparkle)
          PositionedDirectional(
            top: -2,
            end: -2,
            child: Container(
              width: diameter * 0.32,
              height: diameter * 0.32,
              decoration: BoxDecoration(
                  color: c.chipBg, shape: BoxShape.circle),
              child: Icon(Icons.auto_awesome,
                  size: diameter * 0.18, color: c.accentStrong),
            ),
          ),
      ],
    );
  }
}

class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key, this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c = StyliQColors.of(context);
    final isArabic = l10n.isArabic;
    final useCompact = compact || MediaQuery.sizeOf(context).width < 380;
    return GestureDetector(
      onTap: () => context.read<LocaleCubit>().toggle(),
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: useCompact ? 10 : 12, vertical: 8),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: c.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.language, size: 16, color: c.iconPrimary),
            const SizedBox(width: 5),
            Text(
              useCompact
                  ? (isArabic ? 'EN' : 'عر')
                  : (isArabic ? 'EN' : 'العربية'),
              style: l10n.style(AppTextStyles.label
                  .copyWith(fontSize: 12, color: c.textPrimary)),
            ),
          ],
        ),
      ),
    );
  }
}

class BackCircle extends StatelessWidget {
  const BackCircle(
      {super.key,
      this.onTap,
      this.icon = Icons.arrow_back,
      this.dark = false});
  final VoidCallback? onTap;
  final IconData icon;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final c = StyliQColors.of(context);
    final bg    = dark ? c.accentStrong : c.surface;
    final fg    = dark ? c.onAccent     : c.textPrimary;
    final bdCol = dark ? c.accentStrong : c.border;
    return GestureDetector(
      onTap: onTap ?? () => Navigator.of(context).maybePop(),
      child: Container(
        width: 42, height: 42,
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
          border: Border.all(color: bdCol),
        ),
        child: Icon(icon, size: 18, color: fg),
      ),
    );
  }
}

class StyliQTopBar extends StatelessWidget {
  const StyliQTopBar({super.key, this.showBack = true, this.trailing});
  final bool showBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          if (showBack)
            BackCircle(onTap: () => Navigator.of(context).maybePop())
          else
            const SizedBox(width: 42),
          const SizedBox(width: 8),
          const Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: StyliQLogo(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          trailing ?? const LanguageToggle(),
        ],
      ),
    );
  }
}

enum PillVariant { primary, white, accent, surface }
// Keep old names as aliases for backward compat
// ignore: constant_identifier_names
const PillVariant kPillBlack  = PillVariant.primary;
// ignore: constant_identifier_names
const PillVariant kPillCamel  = PillVariant.accent;
// ignore: constant_identifier_names
const PillVariant kPillCream  = PillVariant.surface;

class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = PillVariant.primary,
    this.leading,
    this.showArrow = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final PillVariant variant;
  final Widget? leading;
  final bool showArrow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    final (bg, fg, bd) = switch (variant) {
      PillVariant.primary => (c.accentStrong, c.onAccent, c.accentStrong),
      PillVariant.white   => (c.card,         c.textPrimary, c.border),
      PillVariant.accent  => (c.chipBg,       c.chipText, c.chipBg),
      PillVariant.surface => (c.surface,      c.textPrimary, c.surface),
    };
    final disabled = onPressed == null;
    return Opacity(
      opacity: disabled ? 0.55 : 1.0,
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: Material(
          color: bg,
          borderRadius: BorderRadius.circular(32),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(32),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                    color: bd,
                    width: variant == PillVariant.white ? 1.2 : 0),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (leading != null) ...[
                    IconTheme(
                      data: IconThemeData(color: fg, size: 18),
                      child: leading!,
                    ),
                    const SizedBox(width: 10),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      style: l10n.style(
                          AppTextStyles.button.copyWith(color: fg)),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (showArrow) ...[
                    const SizedBox(width: 10),
                    Icon(Icons.arrow_forward, size: 18, color: fg),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ChipPill extends StatelessWidget {
  const ChipPill(
      {super.key, required this.label, this.icon = Icons.auto_awesome});
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
          color: c.chipBg, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: c.chipText),
          const SizedBox(width: 6),
          Flexible(
            child: Text(label,
                style: l10n.caps.copyWith(color: c.chipText),
                overflow: TextOverflow.ellipsis,
                maxLines: 1),
          ),
        ],
      ),
    );
  }
}

class AtelierField extends StatelessWidget {
  const AtelierField({
    super.key,
    required this.label,
    required this.hint,
    this.icon,
    this.obscure = false,
    this.trailing,
    this.controller,
    this.keyboardType,
  });

  final String label;
  final String hint;
  final IconData? icon;
  final bool obscure;
  final Widget? trailing;
  final TextEditingController? controller;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    final l10n = AppL10n.of(context);
    final c    = StyliQColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: l10n.style(
                AppTextStyles.label.copyWith(color: c.textPrimary))),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          style: l10n.style(
              AppTextStyles.bodyStrong.copyWith(color: c.textPrimary)),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: l10n.style(
                AppTextStyles.body.copyWith(color: c.textSecondary)),
            prefixIcon: icon != null
                ? Icon(icon, size: 19, color: c.iconSecondary)
                : null,
            suffixIcon: trailing,
            filled: true,
            fillColor: c.card,
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 18, vertical: 17),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(28),
              borderSide: BorderSide(color: c.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(28),
              borderSide: BorderSide(color: c.accentStrong, width: 1.2),
            ),
          ),
        ),
      ],
    );
  }
}

class ArchImage extends StatelessWidget {
  const ArchImage({
    super.key,
    required this.asset,
    this.width,
    this.height,
    this.label,
    this.circular = false,
    this.labelSize = 9,
  });
  final String asset;
  final double? width;
  final double? height;
  final String? label;
  final bool circular;
  final double labelSize;

  @override
  Widget build(BuildContext context) {
    final c = StyliQColors.of(context);
    final l10n = AppL10n.of(context);
    final containerWidth = width;
    // When height is null and widget is inside Expanded/Flexible,
    // use double.infinity so it fills the available space.
    final h = (height == null || height!.isInfinite) ? double.infinity : height!;
    final radiusBase = (containerWidth != null && containerWidth.isFinite)
        ? containerWidth
        : 120.0;
    final radius = circular
        ? BorderRadius.circular(radiusBase / 2)
        : BorderRadius.vertical(
            top: Radius.circular(radiusBase / 2),
            bottom: const Radius.circular(18));
    return h == double.infinity
        ? SizedBox.expand(
            child: ClipRRect(
              borderRadius: radius,
              child: _ArchImageContent(
                  asset: asset, label: label, labelSize: labelSize,
                  c: c, l10n: l10n),
            ),
          )
        : Container(
            width: containerWidth,
            height: h,
            decoration: BoxDecoration(borderRadius: radius, color: c.surface),
            child: ClipRRect(
              borderRadius: radius,
              child: _ArchImageContent(
                  asset: asset, label: label, labelSize: labelSize,
                  c: c, l10n: l10n),
            ),
          );
  }
}

/// Internal content for [ArchImage] — image + optional label overlay.
class _ArchImageContent extends StatelessWidget {
  const _ArchImageContent({
    required this.asset,
    required this.label,
    required this.labelSize,
    required this.c,
    required this.l10n,
  });
  final String asset;
  final String? label;
  final double labelSize;
  final StyliQColors c;
  final AppL10n l10n;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        StyliQImage(
          path: asset,
          fit: BoxFit.cover,
        ),
        if (label != null)
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 14, bottom: 7),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withValues(alpha: 0.55)],
                ),
              ),
              child: Text(
                label!,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: l10n.style(AppTextStyles.caps.copyWith(
                    color: c.white, fontSize: labelSize, letterSpacing: 1.0)),
              ),
            ),
          ),
      ],
    );
  }
}

/// Tappable avatar → ProfileScreen via registered factory.
class AvatarButton extends StatelessWidget {
  const AvatarButton({super.key, this.radius = 16});
  final double radius;

  @override
  Widget build(BuildContext context) {
    final avatarPath =
        maybeWatchCubit<ProfileCubit>(context)?.state.profile.avatarPath;
    return GestureDetector(
      onTap: () => _goToProfile(context),
      child: StyliQAvatar(
        avatarPath: avatarPath,
        radius: radius,
      ),
    );
  }

  static void _goToProfile(BuildContext context) {
    final factory = _ProfileScreenFactory.instance;
    if (factory != null) {
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => factory()));
    }
  }
}

class _ProfileScreenFactory {
  static Widget Function()? instance;
}

void registerProfileScreenFactory(Widget Function() factory) {
  _ProfileScreenFactory.instance = factory;
}
