import 'package:flutter/material.dart';

class SlideInFromRightAnimation extends StatefulWidget {
  final Widget child;
  final int delay;
  final Duration duration;

  const SlideInFromRightAnimation({
    super.key,
    required this.child,
    this.delay = 0,
    this.duration = const Duration(milliseconds: 500),
  });

  @override
  // ignore: library_private_types_in_public_api
  _SlideInFromRightAnimationState createState() =>
      _SlideInFromRightAnimationState();
}

class _SlideInFromRightAnimationState extends State<SlideInFromRightAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);

    _offsetAnimation = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _startAnimation();
  }

  void _startAnimation() async {
    await Future.delayed(Duration(milliseconds: widget.delay));
    if (mounted) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(position: _offsetAnimation, child: widget.child);
  }
}

class SlideInRightWidget extends SlideInFromRightAnimation {
  const SlideInRightWidget({
    super.key,
    required super.child,
    super.delay,
    super.duration,
  });
}
