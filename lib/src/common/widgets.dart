/**
 * @Author Awen
 * @Date 2026/04/19
 * @Email wengaolng@gmail.com
 *
 */

import 'package:flutter/material.dart';

import 'theme.dart';

/// Shows a loading indicator while captcha assets are being prepared.
class LoadingWidget extends StatelessWidget {
  final double size;

  const LoadingWidget({super.key, this.size = 68.0});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: const CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(
          GoCaptchaTheme.loadingIconColor,
        ),
        strokeWidth: 3.0,
      ),
    );
  }
}

/// Renders the close action used in captcha headers.
class CloseIconButton extends StatelessWidget {
  final VoidCallback? onTap;
  final double size;

  const CloseIconButton({super.key, this.onTap, this.size = 22.0});

  @override
  Widget build(BuildContext context) {
    final double hitSize = size + 8;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: hitSize,
        height: hitSize,
        child: Center(
          child: Icon(
            Icons.close,
            size: size,
            color: GoCaptchaTheme.iconColor,
          ),
        ),
      ),
    );
  }
}

/// Renders the refresh action used in captcha headers.
class RefreshIconButton extends StatelessWidget {
  final VoidCallback? onTap;
  final double size;

  const RefreshIconButton({super.key, this.onTap, this.size = 22.0});

  @override
  Widget build(BuildContext context) {
    final double hitSize = size + 8;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: hitSize,
        height: hitSize,
        child: Center(
          child: Icon(
            Icons.refresh,
            size: size,
            color: GoCaptchaTheme.iconColor,
          ),
        ),
      ),
    );
  }
}

/// Displays the drag indicator icon shown inside slider handles.
class ArrowsIcon extends StatelessWidget {
  final double size;
  final Color color;

  const ArrowsIcon({
    super.key,
    this.size = 24.0,
    this.color = GoCaptchaTheme.dragIconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.drag_handle,
      size: size,
      color: color,
    );
  }
}
