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
import 'slide_region_config.dart';

/// Presents the free-move slide-region captcha flow.
class SlideRegionCaptcha extends StatefulWidget {
  final SlideRegionConfig config;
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

  const SlideRegionCaptcha({
    Key? key,
    this.config = const SlideRegionConfig(),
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
  State<SlideRegionCaptcha> createState() => _SlideRegionCaptchaState();
}

class _SlideRegionCaptchaState extends State<SlideRegionCaptcha> {
  double _x = 0.0;
  double _y = 0.0;
  double _dragStartGlobalX = 0.0;
  double _dragStartGlobalY = 0.0;
  double _dragOriginX = 0.0;
  double _dragOriginY = 0.0;
  int? _activePointer;
  bool _dragging = false;
  ImageProvider? _imageProvider;
  ImageProvider? _thumbProvider;
  Size? _imageNaturalSize;
  final List<ScrollHoldController> _scrollHolds = <ScrollHoldController>[];
  String _lastImage = '';
  String _lastThumb = '';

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

  double get _maxX =>
      (widget.config.width - _displayTileWidth).clamp(0.0, double.infinity).toDouble();
  double get _maxY =>
      (widget.config.height - _displayTileHeight).clamp(0.0, double.infinity).toDouble();

  @override
  void initState() {
    super.initState();
    _reset();
    _syncProviders();
  }

  @override
  void didUpdateWidget(covariant SlideRegionCaptcha oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncProviders();
    final changed = oldWidget.image != widget.image ||
        oldWidget.thumb != widget.thumb ||
        oldWidget.thumbX != widget.thumbX ||
        oldWidget.thumbY != widget.thumbY ||
        oldWidget.thumbWidth != widget.thumbWidth ||
        oldWidget.thumbHeight != widget.thumbHeight;
    if (changed && !_dragging) {
      _reset();
    }
  }

  /// Synchronizes image providers and refreshes intrinsic image size data.
  void _syncProviders() {
    if (_lastImage != widget.image) {
      _lastImage = widget.image;
      _imageNaturalSize = null;
      _imageProvider = widget.image.isEmpty
          ? null
          : widget.image.startsWith('data:')
              ? ImageHelper.imageProviderFromBase64(widget.image)
              : NetworkImage(widget.image);
      _resolveImageSize();
    }
    if (_lastThumb != widget.thumb) {
      _lastThumb = widget.thumb;
      _thumbProvider = widget.thumb.isEmpty
          ? null
          : widget.thumb.startsWith('data:')
              ? ImageHelper.imageProviderFromBase64(widget.thumb)
              : NetworkImage(widget.thumb);
    }
  }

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

  /// Starts tracking pointer movement on the puzzle piece.
  void _onPointerDown(PointerDownEvent event) {
    if (widget.image.isEmpty || _activePointer != null) return;

    _holdAncestorScrollables();
    _activePointer = event.pointer;
    _dragStartGlobalX = event.position.dx;
    _dragStartGlobalY = event.position.dy;
    _dragOriginX = _x;
    _dragOriginY = _y;

    GestureBinding.instance.pointerRouter.addRoute(
      event.pointer,
      _handlePointerEvent,
    );

    setState(() {
      _dragging = true;
    });
  }

  /// Updates the free-move puzzle position while dragging.
  void _handlePointerEvent(PointerEvent event) {
    if (event.pointer != _activePointer) return;

    if (event is PointerMoveEvent) {
      final nextX = (_dragOriginX + event.position.dx - _dragStartGlobalX)
          .clamp(0.0, _maxX)
          .toDouble();
      final nextY = (_dragOriginY + event.position.dy - _dragStartGlobalY)
          .clamp(0.0, _maxY)
          .toDouble();

      if (nextX != _x || nextY != _y) {
        setState(() {
          _x = nextX;
          _y = nextY;
        });
        widget.onMove?.call(_x, _y);
      }
      return;
    }

    if (event is PointerUpEvent || event is PointerCancelEvent) {
      final submit = event is PointerUpEvent;
      final position = Position(x: _x, y: _y);
      final pointer = _activePointer;
      if (pointer != null) {
        GestureBinding.instance.pointerRouter.removeRoute(
          pointer,
          _handlePointerEvent,
        );
      }
      _activePointer = null;
      _releaseAncestorScrollables();

      if (mounted) {
        setState(() {
          _dragging = false;
        });
      } else {
        _dragging = false;
      }

      if (submit) {
        widget.onConfirm?.call(position, _reset);
      }
    }
  }

  /// Restores the initial puzzle piece position.
  void _reset() {
    final pointer = _activePointer;
    if (pointer != null) {
      GestureBinding.instance.pointerRouter.removeRoute(
        pointer,
        _handlePointerEvent,
      );
    }
    _activePointer = null;
    _releaseAncestorScrollables();
    _x = _displayThumbX;
    _y = _displayThumbY;
    _dragging = false;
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

    Widget child = Padding(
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
      child = Container(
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
        child: child,
      );
    }

    final double wrapperWidth = widget.config.width +
        widget.config.horizontalPadding * 2 +
        (widget.config.showTheme ? 2 : 0);

    return SizedBox(
      width: wrapperWidth,
      child: child,
    );
  }

  /// Builds the title row with close and refresh actions.
  Widget _buildHeader() {
    return SizedBox(
      height: 42,
      child: Row(
        children: [
          Expanded(
            child: Text(
              widget.config.title,
              style: TextStyle(
                fontSize: widget.config.titleFontSize,
                fontWeight: FontWeight.w500,
                color: GoCaptchaTheme.textColor,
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

  /// Builds the image area and movable puzzle piece.
  Widget _buildBody() {
    final hasImage = widget.image.isNotEmpty;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Stack(
        children: [
          SizedBox(
            width: widget.config.width,
            height: widget.config.height,
            child: _buildBackground(hasImage),
          ),
          if (widget.thumb.isNotEmpty && hasImage)
            Positioned(
              left: _x,
              top: _y,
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
                  onPointerDown: _onPointerDown,
                  child: _buildTile(),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Builds the background image layer.
  Widget _buildBackground(bool hasImage) {
    if (!hasImage || _imageProvider == null) {
      return Container(
        color: GoCaptchaTheme.bodyBackgroundColor,
        child: const Center(child: LoadingWidget()),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        Image(
          image: _imageProvider!,
          fit: BoxFit.fill,
          gaplessPlayback: true,
          filterQuality: FilterQuality.none,
          errorBuilder: (_, __, ___) =>
              const Center(child: LoadingWidget()),
        ),
      ],
    );
  }

  /// Builds the movable puzzle tile.
  Widget _buildTile() {
    return SizedBox(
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
    );
  }

  /// Builds the helper footer shown below the image.
  Widget _buildFooter() {
    final hasImage = widget.image.isNotEmpty;
    return Container(
      width: widget.config.width,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE3E9F3)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: hasImage
                  ? const Color(0xFFEAF1FF)
                  : const Color(0xFFF0F2F5),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Icon(
              Icons.open_with_rounded,
              size: widget.config.iconSize,
              color: hasImage
                  ? const Color(0xFF4E7BF2)
                  : const Color(0xFF9CA3AF),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SizedBox(
              height: 36,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  hasImage
                      ? (_dragging
                          ? widget.config.draggingText
                          : widget.config.idleText)
                      : widget.config.loadingText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: widget.config.helperFontSize,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF4B5563),
                    height: 1.35,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void reset() {
    setState(_reset);
  }

  void clear() {
    setState(_reset);
  }

  void refresh() => _handleRefresh();
  void close() => _handleClose();
}
