/**
 * @Author Awen
 * @Date 2026/04/19
 * @Email wengaolng@gmail.com
 *
 */

/// Immutable configuration for the slide-region captcha widget.
class SlideRegionConfig {
  final double width;
  final double height;
  final double thumbWidth;
  final double thumbHeight;
  final double verticalPadding;
  final double horizontalPadding;
  final bool showTheme;
  final String title;
  final String idleText;
  final String draggingText;
  final String loadingText;
  final double iconSize;
  final double titleFontSize;
  final double helperFontSize;
  final bool scope;

  const SlideRegionConfig({
    this.width = 300.0,
    this.height = 220.0,
    this.thumbWidth = 150.0,
    this.thumbHeight = 40.0,
    this.verticalPadding = 16.0,
    this.horizontalPadding = 12.0,
    this.showTheme = true,
    this.title = 'Move the puzzle piece into place',
    this.idleText = 'Drag the puzzle piece freely and release it over the target area',
    this.draggingText = 'The current puzzle position will be submitted on release',
    this.loadingText = 'Loading captcha, please wait…',
    this.iconSize = 22.0,
    this.titleFontSize = 15.0,
    this.helperFontSize = 13.0,
    this.scope = true,
  });

  /// Returns a copy with the provided fields replaced.
  SlideRegionConfig copyWith({
    double? width,
    double? height,
    double? thumbWidth,
    double? thumbHeight,
    double? verticalPadding,
    double? horizontalPadding,
    bool? showTheme,
    String? title,
    String? idleText,
    String? draggingText,
    String? loadingText,
    double? iconSize,
    double? titleFontSize,
    double? helperFontSize,
    bool? scope,
  }) {
    return SlideRegionConfig(
      width: width ?? this.width,
      height: height ?? this.height,
      thumbWidth: thumbWidth ?? this.thumbWidth,
      thumbHeight: thumbHeight ?? this.thumbHeight,
      verticalPadding: verticalPadding ?? this.verticalPadding,
      horizontalPadding: horizontalPadding ?? this.horizontalPadding,
      showTheme: showTheme ?? this.showTheme,
      title: title ?? this.title,
      idleText: idleText ?? this.idleText,
      draggingText: draggingText ?? this.draggingText,
      loadingText: loadingText ?? this.loadingText,
      iconSize: iconSize ?? this.iconSize,
      titleFontSize: titleFontSize ?? this.titleFontSize,
      helperFontSize: helperFontSize ?? this.helperFontSize,
      scope: scope ?? this.scope,
    );
  }
}
