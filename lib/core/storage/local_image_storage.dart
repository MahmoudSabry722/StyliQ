import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Storage subdirectories inside the app's persistent documents folder.
enum ImageBucket {
  wardrobe('wardrobe', maxDimension: 1080, jpegQuality: 82),
  profile('profile', maxDimension: 512, jpegQuality: 85),
  moodboard('moodboard', maxDimension: 1080, jpegQuality: 82),
  outfits('outfits', maxDimension: 1080, jpegQuality: 82);

  const ImageBucket(
    this.folderName, {
    required this.maxDimension,
    required this.jpegQuality,
  });

  final String folderName;
  final int maxDimension;
  final int jpegQuality;
}

/// Manages persistent local image storage, compression, resizing, replacement,
/// and deletion outside SQLite (SQLite stores only the local file path).
class LocalImageStorage {
  LocalImageStorage({
    this._rootDirectoryProvider,
    this._picker,
  });

  static final LocalImageStorage instance = LocalImageStorage();

  static const String _mediaFolderName = 'styliq_media';

  final Future<Directory> Function()? _rootDirectoryProvider;
  final ImagePicker? _picker;
  Directory? _mediaRoot;
  Future<void>? _initFuture;
  int _sequence = 0;

  bool get isInitialized => _mediaRoot != null;

  /// Initializes and creates persistent media directories.
  Future<void> init() {
    if (_mediaRoot != null) return Future.value();
    _initFuture ??= _initDirs();
    return _initFuture!;
  }

  Future<void> _initDirs() async {
    try {
      final base = _rootDirectoryProvider != null
          ? await _rootDirectoryProvider()
          : await getApplicationDocumentsDirectory();
      final root = Directory(p.join(base.path, _mediaFolderName));
      if (!root.existsSync()) {
        root.createSync(recursive: true);
      }
      for (final bucket in ImageBucket.values) {
        final sub = Directory(p.join(root.path, bucket.folderName));
        if (!sub.existsSync()) {
          sub.createSync(recursive: true);
        }
      }
      _mediaRoot = root;
    } catch (_) {
      _initFuture = null;
      rethrow;
    }
  }

  Future<Directory> _bucketDir(ImageBucket bucket) async {
    await init();
    final dir = Directory(p.join(_mediaRoot!.path, bucket.folderName));
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return dir;
  }

  /// Picks an image via camera or gallery, returning raw bytes or null if cancelled.
  Future<Uint8List?> pickImageBytes(ImageSource source) async {
    final picker = _picker ?? ImagePicker();
    final xFile = await picker.pickImage(
      source: source,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 90,
    );
    if (xFile == null) return null;
    return xFile.readAsBytes();
  }

  /// Imports image bytes from [sourceBytes], resizes & compresses them to JPEG,
  /// and saves them into persistent storage under [bucket].
  Future<String> importBytes(
    Uint8List sourceBytes, {
    required ImageBucket bucket,
  }) async {
    if (sourceBytes.isEmpty) {
      throw const FormatException('Cannot import empty image bytes.');
    }

    final processed = await compute(
      _encodeResizedJpeg,
      _ImageProcessArgs(
        bytes: sourceBytes,
        maxDimension: bucket.maxDimension,
        quality: bucket.jpegQuality,
      ),
    );

    final dir = await _bucketDir(bucket);
    _sequence++;
    final timestamp = DateTime.now().microsecondsSinceEpoch;
    final fileName = '${bucket.folderName}_${timestamp}_$_sequence.jpg';
    final targetPath = p.join(dir.path, fileName);
    final tempPath = '$targetPath.tmp';

    final tempFile = File(tempPath);
    await tempFile.writeAsBytes(processed, flush: true);
    await tempFile.rename(targetPath);
    return targetPath;
  }

  /// Imports an image file from [sourceFilePath] into persistent storage.
  Future<String> importFile(
    String sourceFilePath, {
    required ImageBucket bucket,
  }) async {
    final file = File(sourceFilePath);
    if (!file.existsSync()) {
      throw FileSystemException('Source image file not found', sourceFilePath);
    }
    final bytes = await file.readAsBytes();
    return importBytes(bytes, bucket: bucket);
  }

  /// Imports [newBytes] first and deletes [oldPath] only after the new file is saved.
  Future<String> replaceWithBytes({
    required String? oldPath,
    required Uint8List newBytes,
    required ImageBucket bucket,
  }) async {
    final newPath = await importBytes(newBytes, bucket: bucket);
    if (oldPath != null && oldPath != newPath) {
      await deleteManagedImage(oldPath);
    }
    return newPath;
  }

  /// Imports [newSourceFilePath] first and deletes [oldPath] on success.
  Future<String> replaceWithFile({
    required String? oldPath,
    required String newSourceFilePath,
    required ImageBucket bucket,
  }) async {
    final newPath = await importFile(newSourceFilePath, bucket: bucket);
    if (oldPath != null && oldPath != newPath) {
      await deleteManagedImage(oldPath);
    }
    return newPath;
  }

  /// Safely deletes a persisted image file if it is managed inside `styliq_media`.
  /// Bundled `assets/...` paths and already-missing files are ignored safely.
  Future<void> deleteManagedImage(String? path) async {
    if (path == null || path.isEmpty || isAssetPath(path)) return;
    await init();
    final normalizedRoot = p.normalize(_mediaRoot!.path);
    final normalizedTarget = p.normalize(path);
    if (!p.isWithin(normalizedRoot, normalizedTarget)) {
      return;
    }
    try {
      final file = File(normalizedTarget);
      if (file.existsSync()) {
        await file.delete();
      }
    } catch (_) {
      // Ignore filesystem race or permission issues on cleanup.
    }
  }

  static bool isAssetPath(String? path) =>
      path != null && path.startsWith('assets/');

  static bool isValidLocalFile(String? path) {
    if (path == null || path.isEmpty || isAssetPath(path)) return false;
    try {
      final file = File(path);
      if (!file.existsSync()) return false;
      final length = file.lengthSync();
      if (length < 12) return false;
      final raf = file.openSync(mode: FileMode.read);
      try {
        final header = raf.readSync(12);
        return _hasValidImageHeader(header);
      } finally {
        raf.closeSync();
      }
    } catch (_) {
      return false;
    }
  }

  static bool _hasValidImageHeader(List<int> b) {
    if (b.length < 12) return false;
    // JPEG: FF D8 FF
    if (b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF) return true;
    // PNG: 89 50 4E 47 0D 0A 1A 0A
    if (b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47) {
      return true;
    }
    // GIF: GIF8
    if (b[0] == 0x47 && b[1] == 0x49 && b[2] == 0x46 && b[3] == 0x38) {
      return true;
    }
    // WEBP: RIFF....WEBP
    if (b[0] == 0x52 &&
        b[1] == 0x49 &&
        b[2] == 0x46 &&
        b[3] == 0x46 &&
        b[8] == 0x57 &&
        b[9] == 0x45 &&
        b[10] == 0x42 &&
        b[11] == 0x50) {
      return true;
    }
    // BMP: BM
    if (b[0] == 0x42 && b[1] == 0x4D) return true;
    return false;
  }
}

class _ImageProcessArgs {
  const _ImageProcessArgs({
    required this.bytes,
    required this.maxDimension,
    required this.quality,
  });

  final Uint8List bytes;
  final int maxDimension;
  final int quality;
}

Uint8List _encodeResizedJpeg(_ImageProcessArgs args) {
  final decoded = img.decodeImage(args.bytes);
  if (decoded == null) {
    throw const FormatException('Corrupted or unsupported image data.');
  }

  var processed = img.bakeOrientation(decoded);
  if (processed.width > args.maxDimension ||
      processed.height > args.maxDimension) {
    if (processed.width >= processed.height) {
      processed = img.copyResize(
        processed,
        width: args.maxDimension,
        interpolation: img.Interpolation.linear,
      );
    } else {
      processed = img.copyResize(
        processed,
        height: args.maxDimension,
        interpolation: img.Interpolation.linear,
      );
    }
  }

  return Uint8List.fromList(img.encodeJpg(processed, quality: args.quality));
}
