/**
 * @Author Awen
 * @Date 2026/04/19
 * @Email wengaolng@gmail.com
 *
 */

/// Immutable configuration for the rotate captcha widget.
class RotateConfig {
  final double width;
  final double height;
  final double size;
  final double thumbSize;
  final double verticalPadding;
  final double horizontalPadding;
  final bool showTheme;
  final String title;
  final String helperText;
  final double iconSize;
  final double titleFontSize;
  final double helperFontSize;
  final bool scope;

  const RotateConfig({
    this.width = 300.0,
    this.height = 220.0,
    this.size = 220.0,
    this.thumbSize = 0.0,
    this.verticalPadding = 16.0,
    this.horizontalPadding = 12.0,
    this.showTheme = true,
    this.title = 'Rotate the image to the correct angle',
    this.helperText = 'Drag the slider to adjust the rotation angle',
    this.iconSize = 22.0,
    this.titleFontSize = 15.0,
    this.helperFontSize = 13.0,
    this.scope = true,
  });

  /// Returns a copy with the provided fields replaced.
  RotateConfig copyWith({
    double? width,
    double? height,
    double? size,
    double? thumbSize,
    double? verticalPadding,
    double? horizontalPadding,
    bool? showTheme,
    String? title,
    String? helperText,
    double? iconSize,
    double? titleFontSize,
    double? helperFontSize,
    bool? scope,
  }) {
    return RotateConfig(
      width: width ?? this.width,
      height: height ?? this.height,
      size: size ?? this.size,
      thumbSize: thumbSize ?? this.thumbSize,
      verticalPadding: verticalPadding ?? this.verticalPadding,
      horizontalPadding: horizontalPadding ?? this.horizontalPadding,
      showTheme: showTheme ?? this.showTheme,
      title: title ?? this.title,
      helperText: helperText ?? this.helperText,
      iconSize: iconSize ?? this.iconSize,
      titleFontSize: titleFontSize ?? this.titleFontSize,
      helperFontSize: helperFontSize ?? this.helperFontSize,
      scope: scope ?? this.scope,
    );
  }
}
