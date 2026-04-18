/**
 * @Author Awen
 * @Date 2026/04/19
 * @Email wengaolng@gmail.com
 *
 */

import 'package:flutter/material.dart';
import '../common/image_helper.dart';
import '../common/models.dart';
import '../common/theme.dart';
import '../common/widgets.dart';
import 'click_config.dart';

/// Presents the click-based captcha flow.
class ClickCaptcha extends StatefulWidget {
  final ClickConfig config;
  final String image;
  final String thumb;
  final Function(double x, double y)? onClick;
  final ValueChanged<List<ClickDot>>? onDotChanged;
  final Function(List<ClickDot> dots, VoidCallback reset)? onConfirm;
  final VoidCallback? onRefresh;
  final VoidCallback? onClose;

  const ClickCaptcha({
    Key? key,
    this.config = const ClickConfig(),
    required this.image,
    this.thumb = '',
    this.onClick,
    this.onDotChanged,
    this.onConfirm,
    this.onRefresh,
    this.onClose,
  }) : super(key: key);

  @override
  State<ClickCaptcha> createState() => _ClickCaptchaState();
}

class _ClickCaptchaState extends State<ClickCaptcha> {
  final List<ClickDot> _dots = <ClickDot>[];
  final GlobalKey _imageKey = GlobalKey();

  ImageProvider? _imageProvider;
  ImageProvider? _thumbProvider;
  String _lastImageSource = '';
  String _lastThumbSource = '';

  @override
  void initState() {
    super.initState();
    _syncImageProviders();
  }

  @override
  void didUpdateWidget(covariant ClickCaptcha oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncImageProviders();
  }

  /// Keeps image providers in sync with the latest input sources.
  void _syncImageProviders() {
    if (_lastImageSource != widget.image) {
      _lastImageSource = widget.image;
      _imageProvider = ImageHelper.isBase64DataUri(widget.image)
          ? ImageHelper.imageProviderFromBase64(widget.image)
          : (widget.image.isNotEmpty ? NetworkImage(widget.image) : null);
    }

    if (_lastThumbSource != widget.thumb) {
      _lastThumbSource = widget.thumb;
      _thumbProvider = ImageHelper.isBase64DataUri(widget.thumb)
          ? ImageHelper.imageProviderFromBase64(widget.thumb)
          : (widget.thumb.isNotEmpty ? NetworkImage(widget.thumb) : null);
    }
  }

  /// Emits the current dot collection to listeners.
  void _emitDots() {
    widget.onDotChanged?.call(List<ClickDot>.from(_dots));
  }

  /// Records a new click inside the image bounds.
  void _handleImageTap(TapDownDetails details) {
    if (widget.image.isEmpty) return;
    final renderBox = _imageKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final local = renderBox.globalToLocal(details.globalPosition);
    final x = local.dx;
    final y = local.dy;
    if (x < 0 || y < 0 || x > widget.config.width || y > widget.config.height) {
      return;
    }

    setState(() {
      _dots.add(ClickDot(
        key: DateTime.now().microsecondsSinceEpoch,
        index: _dots.length + 1,
        x: x,
        y: y,
      ));
    });
    _emitDots();
    widget.onClick?.call(x, y);
  }

  /// Submits the collected click points.
  void _handleConfirm() {
    if (widget.image.isEmpty || _dots.isEmpty) return;
    widget.onConfirm?.call(List<ClickDot>.from(_dots), _reset);
  }

  /// Clears the current selection state.
  void _reset() {
    setState(() {
      _dots.clear();
    });
    _emitDots();
  }

  /// Resets the widget and requests a fresh captcha.
  void _handleRefresh() {
    _reset();
    widget.onRefresh?.call();
  }

  /// Resets the widget and notifies the close callback.
  void _handleClose() {
    _reset();
    widget.onClose?.call();
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = widget.image.isNotEmpty || widget.thumb.isNotEmpty;

    if (widget.config.width <= 0 || widget.config.height <= 0) {
      return const SizedBox.shrink();
    }

    final wrapperWidth = widget.config.width +
        widget.config.horizontalPadding * 2 +
        (widget.config.showTheme ? 2 : 0);

    Widget content = Padding(
      padding: EdgeInsets.fromLTRB(
        widget.config.horizontalPadding,
        widget.config.verticalPadding,
        widget.config.horizontalPadding,
        widget.config.verticalPadding,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(),
          const SizedBox(height: 12),
          _buildBody(),
          const SizedBox(height: 16),
          _buildFooter(hasImage),
        ],
      ),
    );

    if (widget.config.showTheme) {
      content = Container(
        decoration: BoxDecoration(
          color: GoCaptchaTheme.backgroundColor,
          border: Border.all(color: const Color(0xFFE7EDF6)),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 16,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: content,
      );
    }

    return SizedBox(
      width: wrapperWidth,
      child: content,
    );
  }

  /// Builds the header row with the title and optional hint image.
  Widget _buildHeader() {
    return SizedBox(
      height: 42,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              widget.config.title,
              style: TextStyle(
                fontSize: widget.config.titleFontSize,
                fontWeight: FontWeight.w500,
                color: GoCaptchaTheme.textColor,
                height: 1.1,
              ),
            ),
          ),
          if (widget.thumb.isNotEmpty)
            SizedBox(
              width: widget.config.thumbWidth,
              height: widget.config.thumbHeight,
              child: _thumbProvider == null
                  ? const SizedBox()
                  : Image(
                      image: _thumbProvider!,
                      width: widget.config.thumbWidth,
                      height: widget.config.thumbHeight,
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                      filterQuality: FilterQuality.high,
                      errorBuilder: (_, __, ___) => const SizedBox(),
                    ),
            ),
        ],
      ),
    );
  }

  /// Builds the interactive image area.
  Widget _buildBody() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Stack(
        children: [
          Container(
            width: widget.config.width,
            height: widget.config.height,
            color: GoCaptchaTheme.bodyBackgroundColor,
            child: widget.image.isEmpty
                ? const Center(child: LoadingWidget())
                : GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    key: _imageKey,
                    onTapDown: _handleImageTap,
                    child: _imageProvider == null
                        ? const Center(child: LoadingWidget())
                        : Image(
                            image: _imageProvider!,
                            width: widget.config.width,
                            height: widget.config.height,
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                            filterQuality: FilterQuality.high,
                            errorBuilder: (_, __, ___) =>
                                const Center(child: LoadingWidget()),
                          ),
                  ),
          ),
          if (widget.image.isNotEmpty)
            ..._dots.map((dot) => _buildDot(dot)).toList(),
        ],
      ),
    );
  }

  /// Paints a numbered marker for a clicked point.
  Widget _buildDot(ClickDot dot) {
    return Positioned(
      left: dot.x - widget.config.dotSize / 2 - 1,
      top: dot.y - widget.config.dotSize / 2 - 1,
      child: Container(
        width: widget.config.dotSize,
        height: widget.config.dotSize,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: GoCaptchaTheme.dotBgColor,
          shape: BoxShape.circle,
          border: Border.all(color: GoCaptchaTheme.dotBorderColor, width: 3),
        ),
        child: Text(
          '${dot.index}',
          style: const TextStyle(
            color: GoCaptchaTheme.dotColor,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  /// Builds the action row shown below the image.
  Widget _buildFooter(bool hasImage) {
    final bool canConfirm = hasImage && _dots.isNotEmpty;

    return SizedBox(
      height: 48,
      child: Row(
        children: [
          SizedBox(
            width: 82,
            child: Row(
              children: [
                CloseIconButton(size: widget.config.iconSize, onTap: _handleClose),
                const SizedBox(width: 8),
                RefreshIconButton(size: widget.config.iconSize, onTap: _handleRefresh),
              ],
            ),
          ),
          const Spacer(),
          SizedBox(
            width: 122,
            height: 42,
            child: ElevatedButton(
              onPressed: canConfirm ? _handleConfirm : null,
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: const Color(0xFF5B8DEF),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFFB8CDF8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: EdgeInsets.zero,
              ),
              child: Text(
                widget.config.buttonText,
                style: TextStyle(
                  fontSize: widget.config.buttonFontSize,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void reset() => _reset();
  void clear() => _reset();
  void refresh() => _handleRefresh();
  void close() => _handleClose();
}
