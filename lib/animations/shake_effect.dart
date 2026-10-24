import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

class ShakeEffect extends StatefulWidget {
  final Widget child;
  final Duration interval;
  final double offset;

  const ShakeEffect({
    super.key,
    required this.child,
    this.interval = const Duration(seconds: 1),
    this.offset = 4.0,
  });

  @override
  // ignore: library_private_types_in_public_api
  _ShakeEffectState createState() => _ShakeEffectState();
}

class _ShakeEffectState extends State<ShakeEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late Timer _timer;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(
        milliseconds: 500,
      ),
      vsync: this,
    );

    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    _timer = Timer.periodic(widget.interval, (_) {
      if (mounted) _controller.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        double progress = _animation.value;
        double offset =
            sin(progress * pi * 3) * widget.offset;

        return Transform.translate(
          offset: Offset(offset, 0),
          child: widget.child,
        );
      },
    );
  }
}
