import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImageHelper {
  static final _picker = ImagePicker();

  /// Opens the device gallery, compresses the selected image, and returns
  /// it as a base64 string. Returns null if the user cancels.
  static Future<String?> pickFromGallery() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 75,
    );
    if (picked == null) return null;
    final Uint8List bytes = await picked.readAsBytes();
    return base64Encode(bytes);
  }

  /// Returns true if [data] is a base64-encoded image (not a URL).
  static bool isBase64(String data) => !data.startsWith('http');

  // Images are stored in the database as base64 text. Decoding that text and
  // the image inside it on every rebuild made scrolling and screen changes
  // stutter, because each rebuild produced new bytes that Flutter's image
  // cache could not recognise. Keeping one provider per image lets Flutter
  // decode each picture once and reuse it everywhere it appears.
  static const _maxCachedProviders = 100;
  // Dart map literals keep insertion order, so the first key is the least
  // recently used one.
  static final _providers = <String, ImageProvider>{};

  /// Cache key for a base64 image: its length plus its last characters.
  /// The start of every JPEG is near-identical, while the end is unique, and
  /// this avoids hashing the whole (100k+ character) string on every build.
  static String _keyFor(String data) {
    const tail = 256;
    final start = data.length > tail ? data.length - tail : 0;
    return '${data.length}:${data.substring(start)}';
  }

  static ImageProvider? _providerFor(String data) {
    if (!isBase64(data)) return NetworkImage(data);
    final key = _keyFor(data);
    final cached = _providers.remove(key);
    if (cached != null) {
      _providers[key] = cached; // mark as recently used
      return cached;
    }
    try {
      final provider = MemoryImage(base64Decode(data));
      _providers[key] = provider;
      if (_providers.length > _maxCachedProviders) {
        _providers.remove(_providers.keys.first);
      }
      return provider;
    } catch (_) {
      return null;
    }
  }

  /// Builds an image widget that handles both base64 strings and http URLs.
  static Widget buildImage(
    String? imageData, {
    BoxFit fit = BoxFit.cover,
    Widget? placeholder,
  }) {
    final fallback = placeholder ?? const SizedBox.shrink();
    if (imageData == null || imageData.isEmpty) return fallback;

    final provider = _providerFor(imageData);
    if (provider == null) return fallback;

    return Image(
      image: provider,
      fit: fit,
      // Keep showing the current picture while a new one loads instead of
      // flashing empty.
      gaplessPlayback: true,
      errorBuilder: (_, __, ___) => fallback,
    );
  }
}
