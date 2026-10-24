import 'package:flutter/material.dart';

/// A reusable animation widget for list items that fades in and slides 
/// slightly from the right or left.
class ListFadeSlideAnimation extends StatefulWidget {
  final Widget child;
  final int index;
  final int delayMultiplier;
  final Offset beginOffset;
  final Duration duration;

  const ListFadeSlideAnimation({
    super.key,
    required this.child,
    required this.index,
    this.delayMultiplier = 60,
    this.beginOffset = const Offset(0.08, 0),
    this.duration = const Duration(milliseconds: 400),
  });

  @override
  State<ListFadeSlideAnimation> createState() => _ListFadeSlideAnimationState();
}

class _ListFadeSlideAnimationState extends State<ListFadeSlideAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _opacity;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _opacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
    _slide = Tween<Offset>(
      begin: widget.beginOffset,
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));

    Future.delayed(Duration(milliseconds: widget.index * widget.delayMultiplier), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}
