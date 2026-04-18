/**
 * @Author Awen
 * @Date 2026/04/19
 * @Email wengaolng@gmail.com
 *
 */

/// Immutable configuration for the slide captcha widget.
class SlideConfig {
  final double width;
  final double height;
  final double thumbWidth;
  final double thumbHeight;
  final double verticalPadding;
  final double horizontalPadding;
  final bool showTheme;
  final String title;
  final String helperText;
  final double iconSize;
  final double titleFontSize;
  final double helperFontSize;
  final bool scope;

  const SlideConfig({
    this.width = 300.0,
    this.height = 220.0,
    this.thumbWidth = 150.0,
    this.thumbHeight = 40.0,
    this.verticalPadding = 16.0,
    this.horizontalPadding = 12.0,
    this.showTheme = true,
    this.title = 'Complete the puzzle by dragging the slider',
    this.helperText = 'Drag the slider to the right to complete the puzzle',
    this.iconSize = 22.0,
    this.titleFontSize = 15.0,
    this.helperFontSize = 13.0,
    this.scope = true,
  });

  /// Returns a copy with the provided fields replaced.
  SlideConfig copyWith({
    double? width,
    double? height,
    double? thumbWidth,
    double? thumbHeight,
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
    return SlideConfig(
      width: width ?? this.width,
      height: height ?? this.height,
      thumbWidth: thumbWidth ?? this.thumbWidth,
      thumbHeight: thumbHeight ?? this.thumbHeight,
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
