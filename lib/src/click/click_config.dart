/**
 * @Author Awen
 * @Date 2026/04/19
 * @Email wengaolng@gmail.com
 *
 */

/// Immutable configuration for the click captcha widget.
class ClickConfig {
  final double width;
  final double height;
  final double thumbWidth;
  final double thumbHeight;
  final double verticalPadding;
  final double horizontalPadding;
  final bool showTheme;
  final String title;
  final String buttonText;
  final double iconSize;
  final double titleFontSize;
  final double buttonFontSize;
  final double dotSize;

  const ClickConfig({
    this.width = 300.0,
    this.height = 220.0,
    this.thumbWidth = 150.0,
    this.thumbHeight = 40.0,
    this.verticalPadding = 16.0,
    this.horizontalPadding = 12.0,
    this.showTheme = true,
    this.title = 'Click the targets in order',
    this.buttonText = 'Verify',
    this.iconSize = 22.0,
    this.titleFontSize = 15.0,
    this.buttonFontSize = 17.0,
    this.dotSize = 24.0,
  });

  /// Returns a copy with the provided fields replaced.
  ClickConfig copyWith({
    double? width,
    double? height,
    double? thumbWidth,
    double? thumbHeight,
    double? verticalPadding,
    double? horizontalPadding,
    bool? showTheme,
    String? title,
    String? buttonText,
    double? iconSize,
    double? titleFontSize,
    double? buttonFontSize,
    double? dotSize,
  }) {
    return ClickConfig(
      width: width ?? this.width,
      height: height ?? this.height,
      thumbWidth: thumbWidth ?? this.thumbWidth,
      thumbHeight: thumbHeight ?? this.thumbHeight,
      verticalPadding: verticalPadding ?? this.verticalPadding,
      horizontalPadding: horizontalPadding ?? this.horizontalPadding,
      showTheme: showTheme ?? this.showTheme,
      title: title ?? this.title,
      buttonText: buttonText ?? this.buttonText,
      iconSize: iconSize ?? this.iconSize,
      titleFontSize: titleFontSize ?? this.titleFontSize,
      buttonFontSize: buttonFontSize ?? this.buttonFontSize,
      dotSize: dotSize ?? this.dotSize,
    );
  }
}
