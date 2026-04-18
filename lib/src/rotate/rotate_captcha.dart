/**
 * @Author Awen
 * @Date 2026/04/19
 * @Email wengaolng@gmail.com
 *
 */

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;

import '../common/image_helper.dart';
import '../common/theme.dart';
import '../common/widgets.dart';
import 'rotate_config.dart';

/// Presents the rotate captcha flow.
class RotateCaptcha extends StatefulWidget {
  final RotateConfig config;
  final String image;
  final String thumb;
  final double angle;
  final Function(double angle)? onRotate;
  final Function(double angle, VoidCallback reset)? onConfirm;
  final VoidCallback? onRefresh;
  final VoidCallback? onClose;

  const RotateCaptcha({
    Key? key,
    this.config = const RotateConfig(),
    required this.image,
    this.thumb = '',
    this.angle = 0.0,
    this.onRotate,
    this.onConfirm,
    this.onRefresh,
    this.onClose,
  }) : super(key: key);

  @override
  State<RotateCaptcha> createState() => _RotateCaptchaState();
}

class _RotateCaptchaState extends State<RotateCaptcha> {
  static const double _dragHandleWidth = 82.0;
  static const double _dragHandleHeight = 50.0;
  static const double _trackHeight = 28.0;

  double _dragLeft = 0.0;
  double _thumbAngle = 0.0;
  double _dragStartGlobalX = 0.0;
  double _dragOriginLeft = 0.0;
  int? _activePointer;
  bool _isDragging = false;
  bool _isFreeze = false;

  ImageProvider? _imageProvider;
  ImageProvider? _thumbProvider;
  final List<ScrollHoldController> _scrollHolds = <ScrollHoldController>[];
  String _lastImageSource = '';
  String _lastThumbSource = '';

  @override
  void initState() {
    super.initState();
    _thumbAngle = widget.angle;
    _syncImageProviders();
  }

  @override
  void didUpdateWidget(covariant RotateCaptcha oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncImageProviders();

    final bool sourceChanged =
        oldWidget.image != widget.image || oldWidget.thumb != widget.thumb;

    if (sourceChanged && !_isDragging) {
      _resetState();
      return;
    }

    if (!_isFreeze && widget.angle != oldWidget.angle) {
      _thumbAngle = widget.angle;
    }
  }

  /// Synchronizes image providers with the latest inputs.
  void _syncImageProviders() {
    if (_lastImageSource != widget.image) {
      _lastImageSource = widget.image;
      _imageProvider = widget.image.isNotEmpty
          ? (widget.image.startsWith('data:')
              ? ImageHelper.imageProviderFromBase64(widget.image)
              : NetworkImage(widget.image))
          : null;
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

  double get _imageSize => widget.config.size > 0 ? widget.config.size : 220.0;

  double get _thumbSize {
    if (widget.config.thumbSize > 0) {
      return (widget.config.thumbSize / 220.0 * _imageSize)
          .clamp(1.0, _imageSize)
          .toDouble();
    }
    return _imageSize;
  }

  double get _sliderMaxLeft =>
      (widget.config.width - _dragHandleWidth)
          .clamp(0.0, double.infinity)
          .toDouble();

  double get _maxAngleDelta => 360.0 - widget.angle;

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

  /// Updates the rotation state while the active pointer moves.
  void _handleSliderPointerEvent(PointerEvent event) {
    if (event.pointer != _activePointer) return;

    if (event is PointerMoveEvent) {
      final double newLeft = (_dragOriginLeft + event.position.dx - _dragStartGlobalX)
          .clamp(0.0, _sliderMaxLeft)
          .toDouble();
      final double progress = _sliderMaxLeft <= 0 ? 0.0 : (newLeft / _sliderMaxLeft);
      final double nextAngle = widget.angle + (_maxAngleDelta * progress);
      final double clampedAngle = nextAngle.clamp(widget.angle, 360.0).toDouble();

      if (newLeft != _dragLeft || clampedAngle != _thumbAngle) {
        setState(() {
          _dragLeft = newLeft;
          _thumbAngle = clampedAngle;
        });
        widget.onRotate?.call(_thumbAngle);
      }
      return;
    }

    if (event is PointerUpEvent || event is PointerCancelEvent) {
      final bool submit = event is PointerUpEvent;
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
        widget.onConfirm?.call(_thumbAngle, _resetState);
      }
    }
  }

  /// Restores the initial rotation state.
  void _resetState() {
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
    _thumbAngle = widget.angle;
    _isDragging = false;
    _isFreeze = false;
  }

  /// Resets the widget and requests a fresh captcha.
  void _handleRefresh() {
    setState(_resetState);
    widget.onRefresh?.call();
  }

  /// Resets the widget and notifies the close callback.
  void _handleClose() {
    setState(_resetState);
    widget.onClose?.call();
  }

  @override
  void dispose() {
    final int? pointer = _activePointer;
    if (pointer != null) {
      GestureBinding.instance.pointerRouter.removeRoute(
        pointer,
        _handleSliderPointerEvent,
      );
    }
    _activePointer = null;
    _releaseAncestorScrollables();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.config.width <= 0 || widget.config.height <= 0 || widget.config.size <= 0) {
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

  /// Builds the rotatable image area.
  Widget _buildBody() {
    final bool hasImage = widget.image.isNotEmpty;

    return SizedBox(
      width: widget.config.width,
      height: widget.config.height,
      child: Center(
        child: SizedBox(
          width: _imageSize,
          height: _imageSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              ClipOval(
                child: SizedBox(
                  width: _imageSize,
                  height: _imageSize,
                  child: !hasImage || _imageProvider == null
                      ? Container(
                          color: GoCaptchaTheme.bodyBackgroundColor,
                          child: const Center(child: LoadingWidget()),
                        )
                      : Image(
                          image: _imageProvider!,
                          width: _imageSize,
                          height: _imageSize,
                          fit: BoxFit.cover,
                          gaplessPlayback: true,
                          filterQuality: FilterQuality.high,
                          errorBuilder: (_, __, ___) =>
                              const Center(child: LoadingWidget()),
                        ),
                ),
              ),
              if (widget.thumb.isNotEmpty && hasImage)
                Transform.rotate(
                  angle: _thumbAngle * math.pi / 180,
                  child: SizedBox(
                    width: _thumbSize,
                    height: _thumbSize,
                    child: ClipOval(
                      child: _thumbProvider != null
                          ? Image(
                              image: _thumbProvider!,
                              width: _thumbSize,
                              height: _thumbSize,
                              fit: BoxFit.contain,
                              gaplessPlayback: true,
                              filterQuality: FilterQuality.high,
                              errorBuilder: (_, __, ___) => const SizedBox(),
                            )
                          : const SizedBox(),
                    ),
                  ),
                ),
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFFE5E7EB),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the slider track and handle used for rotation.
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

  void reset() => _resetState();
  void clear() => _resetState();
  void refresh() => _handleRefresh();
  void close() => _handleClose();
}
