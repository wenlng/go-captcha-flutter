/**
 * @Author Awen
 * @Date 2026/04/19
 * @Email wengaolng@gmail.com
 *
 */

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Utility helpers for decoding and building captcha images.
class ImageHelper {
  /// Extracts raw bytes from a base64 string or data URI.
  static Uint8List? bytesFromBase64(String base64String) {
    try {
      String base64Data = base64String;
      if (base64String.startsWith('data:')) {
        final int commaIndex = base64String.indexOf(',');
        if (commaIndex != -1) {
          base64Data = base64String.substring(commaIndex + 1);
        }
      }
      return base64Decode(base64Data);
    } catch (_) {
      return null;
    }
  }

  /// Builds an [ImageProvider] from a base64 string when possible.
  static ImageProvider? imageProviderFromBase64(String base64String) {
    final Uint8List? bytes = bytesFromBase64(base64String);
    if (bytes == null) {
      return null;
    }
    return MemoryImage(bytes);
  }

  /// Builds an [Image] widget from a base64 string or data URI.
  static Widget buildImageFromBase64(
    String base64String, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    Widget? errorWidget,
    FilterQuality filterQuality = FilterQuality.high,
    bool gaplessPlayback = true,
  }) {
    final Uint8List? bytes = bytesFromBase64(base64String);
    if (bytes == null) {
      return errorWidget ?? const SizedBox();
    }

    return Image.memory(
      bytes,
      width: width,
      height: height,
      fit: fit,
      filterQuality: filterQuality,
      gaplessPlayback: gaplessPlayback,
      errorBuilder: (_, __, ___) => errorWidget ?? const SizedBox(),
    );
  }

  /// Resolves the intrinsic size of an [ImageProvider].
  static Future<Size?> imageSizeFromProvider(ImageProvider provider) {
    final Completer<Size?> completer = Completer<Size?>();
    final ImageStream stream = provider.resolve(const ImageConfiguration());
    late final ImageStreamListener listener;

    listener = ImageStreamListener(
      (ImageInfo image, bool synchronousCall) {
        stream.removeListener(listener);
        if (!completer.isCompleted) {
          completer.complete(
            Size(
              image.image.width.toDouble(),
              image.image.height.toDouble(),
            ),
          );
        }
      },
      onError: (_, __) {
        stream.removeListener(listener);
        if (!completer.isCompleted) {
          completer.complete(null);
        }
      },
    );

    stream.addListener(listener);
    return completer.future;
  }

  /// Returns whether the provided string looks like an image data URI.
  static bool isBase64DataUri(String? url) {
    if (url == null || url.isEmpty) {
      return false;
    }
    return url.startsWith('data:image/');
  }
}
