/**
 * @Author Awen
 * @Date 2026/04/19
 * @Email wengaolng@gmail.com
 *
 */

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../common/image_helper.dart';
import '../common/models.dart';
import '../common/theme.dart';
import '../common/widgets.dart';
import 'slide_config.dart';

/// Presents the classic slider captcha flow.
class SlideCaptcha extends StatefulWidget {
  final SlideConfig config;
  final String image;
  final String thumb;
  final double thumbX;
  final double thumbY;
  final double thumbWidth;
  final double thumbHeight;
  final Function(double x, double y)? onMove;
  final Function(Position position, VoidCallback reset)? onConfirm;
  final VoidCallback? onRefresh;
  final VoidCallback? onClose;

  const SlideCaptcha({
    Key? key,
    this.config = const SlideConfig(),
    required this.image,
    this.thumb = '',
    this.thumbX = 0.0,
    this.thumbY = 0.0,
    this.thumbWidth = 0.0,
    this.thumbHeight = 0.0,
    this.onMove,
    this.onConfirm,
    this.onRefresh,
    this.onClose,
  }) : super(key: key);

  @override
  State<SlideCaptcha> createState() => _SlideCaptchaState();
}

class _SlideCaptchaState extends State<SlideCaptcha> {
  static const double _dragHandleWidth = 82.0;
  static const double _dragHandleHeight = 50.0;
  static const double _trackHeight = 28.0;

  double _dragLeft = 0.0;
  double _thumbLeft = 0.0;
  double _dragStartGlobalX = 0.0;
  double _dragOriginLeft = 0.0;
  int? _activePointer;
  bool _isDragging = false;
  bool _isFreeze = false;

  ImageProvider? _imageProvider;
  ImageProvider? _thumbProvider;
  Size? _imageNaturalSize;
  final List<ScrollHoldController> _scrollHolds = <ScrollHoldController>[];
  String _lastImageSource = '';
  String _lastThumbSource = '';

  @override
  void initState() {
    super.initState();
    _thumbLeft = _displayThumbX;
    _syncImageProviders();
  }

  @override
  void didUpdateWidget(covariant SlideCaptcha oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncImageProviders();

    final bool sourceChanged =
        oldWidget.image != widget.image ||
        oldWidget.thumb != widget.thumb ||
        oldWidget.thumbY != widget.thumbY ||
        oldWidget.thumbWidth != widget.thumbWidth ||
        oldWidget.thumbHeight != widget.thumbHeight;

    if (sourceChanged && !_isDragging) {
      _reset();
      return;
    }

    if (!_isFreeze && widget.thumbX != oldWidget.thumbX) {
      _thumbLeft = _displayThumbX;
    }
  }

  /// Synchronizes image providers and refreshes intrinsic image size data.
  void _syncImageProviders() {
    if (_lastImageSource != widget.image) {
      _lastImageSource = widget.image;
      _imageNaturalSize = null;
      _imageProvider = widget.image.isNotEmpty
          ? (widget.image.startsWith('data:')
              ? ImageHelper.imageProviderFromBase64(widget.image)
              : NetworkImage(widget.image))
          : null;
      _resolveImageSize();
    }

    if (_lastThumbSource != widget.thumb) {
      _lastThumbSource = widget.thumb;
      _thumbProvider = widget.thumb.isNotEmpty
          ? (widget.thumb.startsWith('data:')
              ? ImageHelper.imageProviderFromBase64(widget.thumb)
              : NetworkImage(widget.thumb))
          : null;
    }
  }

  /// Resolves the intrinsic size of the background image.
  void _resolveImageSize() {
    final provider = _imageProvider;
    if (provider == null) return;

    ImageHelper.imageSizeFromProvider(provider).then((size) {
      if (!mounted || provider != _imageProvider || size == null) return;
      setState(() {
        _imageNaturalSize = size;
      });
    });
  }

  double get _tileWidth =>
      widget.thumbWidth > 0 ? widget.thumbWidth : widget.config.thumbWidth;

  double get _tileHeight =>
      widget.thumbHeight > 0 ? widget.thumbHeight : widget.config.thumbHeight;

  double get _scaleX {
    final naturalWidth = _imageNaturalSize?.width ?? widget.config.width;
    if (naturalWidth <= 0) return 1.0;
    return widget.config.width / naturalWidth;
  }

  double get _scaleY {
    final naturalHeight = _imageNaturalSize?.height ?? widget.config.height;
    if (naturalHeight <= 0) return 1.0;
    return widget.config.height / naturalHeight;
  }

  double get _displayThumbX => widget.thumbX * _scaleX;
  double get _displayThumbY => widget.thumbY * _scaleY;
  double get _displayTileWidth => _tileWidth * _scaleX;
  double get _displayTileHeight => _tileHeight * _scaleY;

  double get _sliderMaxLeft =>
      (widget.config.width - _dragHandleWidth).clamp(0.0, double.infinity).toDouble();

  double get _pieceMaxLeft =>
      (widget.config.width - _displayTileWidth).clamp(0.0, double.infinity).toDouble();

  /// Prevents ancestor scrollables from reacting during a drag gesture.
  void _holdAncestorScrollables() {
    if (!widget.config.scope) {
      return;
    }

    _releaseAncestorScrollables();

    ScrollableState? scrollable = Scrollable.maybeOf(context);
    while (scrollable != null) {
      _scrollHolds.add(scrollable.position.hold(() {}));
      final ancestorContext = scrollable.context;
      scrollable = ancestorContext.findAncestorStateOfType<ScrollableState>();
      if (scrollable != null && identical(scrollable.context, ancestorContext)) {
        break;
      }
    }
  }

  /// Releases any held ancestor scrollables.
  void _releaseAncestorScrollables() {
    for (final hold in _scrollHolds) {
      hold.cancel();
    }
    _scrollHolds.clear();
  }

  /// Starts tracking pointer movement on the slider handle.
  void _onSliderPointerDown(PointerDownEvent event) {
    if (widget.image.isEmpty || _activePointer != null) return;

    _holdAncestorScrollables();
    _activePointer = event.pointer;
    _dragStartGlobalX = event.position.dx;
    _dragOriginLeft = _dragLeft;

    GestureBinding.instance.pointerRouter.addRoute(
      event.pointer,
      _handleSliderPointerEvent,
    );

    setState(() {
      _isDragging = true;
      _isFreeze = true;
    });
  }

  /// Updates slider state while the active pointer moves.
  void _handleSliderPointerEvent(PointerEvent event) {
    if (event.pointer != _activePointer) return;

    if (event is PointerMoveEvent) {
      final double newLeft = (_dragOriginLeft + event.position.dx - _dragStartGlobalX)
          .clamp(0.0, _sliderMaxLeft)
          .toDouble();
      final double progress = _sliderMaxLeft <= 0 ? 0.0 : (newLeft / _sliderMaxLeft);
      final double newThumbLeft =
          _displayThumbX + ((_pieceMaxLeft - _displayThumbX) * progress);
      final double clampedThumbLeft =
          newThumbLeft.clamp(_displayThumbX, _pieceMaxLeft).toDouble();

      if (newLeft != _dragLeft || clampedThumbLeft != _thumbLeft) {
        setState(() {
          _dragLeft = newLeft;
          _thumbLeft = clampedThumbLeft;
        });
        widget.onMove?.call(_thumbLeft, widget.thumbY);
      }
      return;
    }

    if (event is PointerUpEvent || event is PointerCancelEvent) {
      final bool submit = event is PointerUpEvent;
      final Position position = Position(
        x: _thumbLeft,
        y: _displayThumbY,
      );
      final int? pointer = _activePointer;
      if (pointer != null) {
        GestureBinding.instance.pointerRouter.removeRoute(
          pointer,
          _handleSliderPointerEvent,
        );
      }
      _activePointer = null;
      _releaseAncestorScrollables();

      if (mounted) {
        setState(() {
          _isDragging = false;
          _isFreeze = false;
        });
      } else {
        _isDragging = false;
        _isFreeze = false;
      }

      if (submit) {
        widget.onConfirm?.call(position, _reset);
      }
    }
  }

  /// Restores the initial slider and tile positions.
  void _reset() {
    final int? pointer = _activePointer;
    if (pointer != null) {
      GestureBinding.instance.pointerRouter.removeRoute(
        pointer,
        _handleSliderPointerEvent,
      );
    }
    _activePointer = null;
    _releaseAncestorScrollables();
    _dragLeft = 0.0;
    _thumbLeft = _displayThumbX;
    _isDragging = false;
    _isFreeze = false;
  }

  /// Resets the widget and requests a fresh captcha.
  void _handleRefresh() {
    setState(_reset);
    widget.onRefresh?.call();
  }

  /// Resets the widget and notifies the close callback.
  void _handleClose() {
    setState(_reset);
    widget.onClose?.call();
  }

  @override
  void dispose() {
    _reset();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.config.width <= 0 || widget.config.height <= 0) {
      return const SizedBox.shrink();
    }

    final double wrapperWidth = widget.config.width +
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
          _buildFooter(),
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

  /// Builds the title row with close and refresh actions.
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
          CloseIconButton(size: widget.config.iconSize, onTap: _handleClose),
          const SizedBox(width: 8),
          RefreshIconButton(size: widget.config.iconSize, onTap: _handleRefresh),
        ],
      ),
    );
  }

  /// Builds the puzzle image and the movable puzzle piece.
  Widget _buildBody() {
    final bool hasImage = widget.image.isNotEmpty;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Stack(
        children: [
          Container(
            width: widget.config.width,
            height: widget.config.height,
            color: GoCaptchaTheme.bodyBackgroundColor,
            child: !hasImage
                ? const Center(child: LoadingWidget())
                : _imageProvider == null
                    ? const Center(child: LoadingWidget())
                    : Image(
                        image: _imageProvider!,
                        width: widget.config.width,
                        height: widget.config.height,
                        fit: BoxFit.fill,
                        gaplessPlayback: true,
                        filterQuality: FilterQuality.none,
                        errorBuilder: (_, __, ___) =>
                            const Center(child: LoadingWidget()),
                      ),
          ),
          if (widget.thumb.isNotEmpty && hasImage)
            Positioned(
              left: _thumbLeft,
              top: _displayThumbY,
              child: IgnorePointer(
                child: SizedBox(
                  width: _displayTileWidth,
                  height: _displayTileHeight,
                  child: _thumbProvider != null
                      ? Image(
                          image: _thumbProvider!,
                          width: _displayTileWidth,
                          height: _displayTileHeight,
                          fit: BoxFit.fill,
                          gaplessPlayback: true,
                          filterQuality: FilterQuality.none,
                          errorBuilder: (_, __, ___) => const SizedBox(),
                        )
                      : (widget.thumb.isNotEmpty
                          ? ImageHelper.buildImageFromBase64(
                              widget.thumb,
                              width: _displayTileWidth,
                              height: _displayTileHeight,
                              fit: BoxFit.fill,
                              filterQuality: FilterQuality.none,
                              errorWidget: const SizedBox(),
                            )
                          : const SizedBox()),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Builds the slider track and handle.
  Widget _buildFooter() {
    final bool hasImage = widget.image.isNotEmpty;
    final double progress = _sliderMaxLeft <= 0 ? 0.0 : (_dragLeft / _sliderMaxLeft);

    return SizedBox(
      width: widget.config.width,
      height: _dragHandleHeight,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          Container(
            width: widget.config.width,
            height: _trackHeight,
            decoration: BoxDecoration(
              color: const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: hasImage ? (_dragLeft + _dragHandleWidth / 2) : 0,
            height: _trackHeight,
            decoration: BoxDecoration(
              color: const Color(0xFFDEE9FF),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          if (hasImage && !_isDragging && progress <= 0.001)
            Positioned.fill(
              child: IgnorePointer(
                child: Center(
                  child: Text(
                    widget.config.helperText,
                    style: TextStyle(
                      fontSize: widget.config.helperFontSize,
                      fontWeight: FontWeight.w500,
                      color: Colors.black.withValues(alpha: 0.35),
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            left: _dragLeft,
            child: RawGestureDetector(
              behavior: HitTestBehavior.opaque,
              gestures: {
                EagerGestureRecognizer:
                    GestureRecognizerFactoryWithHandlers<
                      EagerGestureRecognizer
                    >(
                      () => EagerGestureRecognizer(),
                      (EagerGestureRecognizer recognizer) {},
                    ),
              },
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: hasImage ? _onSliderPointerDown : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  width: _dragHandleWidth,
                  height: _dragHandleHeight,
                  decoration: BoxDecoration(
                    color: hasImage
                        ? const Color(0xFF4E7BF2)
                        : const Color(0xFFB8CDF8),
                    borderRadius:
                        BorderRadius.circular(_dragHandleHeight / 2),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF4E7BF2).withValues(alpha: hasImage ? 0.22 : 0.0),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: widget.config.iconSize,
                      color: Colors.white,
                    ),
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
