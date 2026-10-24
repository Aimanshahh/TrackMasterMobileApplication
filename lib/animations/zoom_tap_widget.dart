import 'package:flutter/material.dart';

/// A widget that applies a smooth scale-down animation on tap.
///
/// Rules:
///  - ALL tappable widgets in the app MUST use this widget.
///  - Supports optional [onLongPress] for contextual actions.
///  - Animation plays on both tap and long-press down.
class ZoomTapWidget extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const ZoomTapWidget({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
  });

  @override
  State<ZoomTapWidget> createState() => _ZoomTapWidgetState();
}

class _ZoomTapWidgetState extends State<ZoomTapWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  bool get _hasCallback =>
      widget.onTap != null || widget.onLongPress != null;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.95,
      upperBound: 1.0,
    )..value = 1.0;
    _animation = _controller;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (_hasCallback) _controller.reverse();
  }

  void _onTapUp(TapUpDetails details) {
    if (_hasCallback) {
      _controller.forward();
      widget.onTap?.call();
    }
  }

  void _onTapCancel() {
    if (_hasCallback) _controller.forward();
  }

  void _onLongPress() {
    _controller.forward();
    widget.onLongPress?.call();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onLongPress: widget.onLongPress != null ? _onLongPress : null,
      behavior: HitTestBehavior.opaque,
      child: ScaleTransition(
        scale: _animation,
        child: widget.child,
      ),
    );
  }
}
