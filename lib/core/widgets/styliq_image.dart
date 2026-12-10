import 'dart:io';

import 'package:flutter/material.dart';

import '../storage/local_image_storage.dart';
import '../theme/styliq_colors.dart';

/// Displays either a bundled asset image (`assets/...`) or a persisted local
/// file path, safely falling back to a themed placeholder if the file is
/// missing or corrupted.
class StyliQImage extends StatelessWidget {
  const StyliQImage({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.fallbackIcon = Icons.checkroom_outlined,
  });

  final String path;
  final BoxFit fit;
  final double? width;
  final double? height;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final c = StyliQColors.of(context);
    if (path.isEmpty) {
      return _FallbackBox(
        width: width,
        height: height,
        icon: fallbackIcon,
        c: c,
      );
    }

    if (LocalImageStorage.isAssetPath(path)) {
      return Image.asset(
        path,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (_, __, ___) => _FallbackBox(
          width: width,
          height: height,
          icon: fallbackIcon,
          c: c,
        ),
      );
    }

    if (!LocalImageStorage.isValidLocalFile(path)) {
      return _FallbackBox(
        width: width,
        height: height,
        icon: fallbackIcon,
        c: c,
      );
    }

    return Image.file(
      File(path),
      fit: fit,
      width: width,
      height: height,
      errorBuilder: (_, __, ___) => _FallbackBox(
        width: width,
        height: height,
        icon: fallbackIcon,
        c: c,
      ),
    );
  }
}

class _FallbackBox extends StatelessWidget {
  const _FallbackBox({
    required this.width,
    required this.height,
    required this.icon,
    required this.c,
  });

  final double? width;
  final double? height;
  final IconData icon;
  final StyliQColors c;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: c.surface,
      child: Center(
        child: Icon(icon, color: c.accent, size: 28),
      ),
    );
  }
}

/// Circular avatar that safely resolves a persisted local portrait path or
/// falls back to the bundled default portrait asset.
class StyliQAvatar extends StatelessWidget {
  const StyliQAvatar({
    super.key,
    this.avatarPath,
    this.radius = 16,
    this.defaultAsset = 'assets/images/avatar.jpg',
  });

  final String? avatarPath;
  final double radius;
  final String defaultAsset;

  @override
  Widget build(BuildContext context) {
    final c = StyliQColors.of(context);
    final hasLocalFile = LocalImageStorage.isValidLocalFile(avatarPath);
    final path = hasLocalFile
        ? avatarPath!
        : (LocalImageStorage.isAssetPath(avatarPath)
            ? avatarPath!
            : defaultAsset);

    return CircleAvatar(
      radius: radius,
      backgroundColor: c.surface,
      child: ClipOval(
        child: SizedBox(
          width: radius * 2,
          height: radius * 2,
          child: StyliQImage(
            path: path,
            fit: BoxFit.cover,
            fallbackIcon: Icons.person_outline,
          ),
        ),
      ),
    );
  }
}
