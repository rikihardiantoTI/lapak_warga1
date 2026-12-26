import 'dart:async';

import 'package:flutter/material.dart';

/// Animasi masuk bertahap: fade + slide naik + sedikit scale.
///
/// [index] menentukan jeda berurutan (70ms per index, dibatasi agar daftar
/// panjang tidak terasa lambat). [delay] bisa dipakai untuk jeda manual.
class AnimatedEntrance extends StatefulWidget {
  const AnimatedEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.delay,
    this.duration = const Duration(milliseconds: 450),
  });

  final Widget child;
  final int index;
  final Duration? delay;
  final Duration duration;

  @override
  State<AnimatedEntrance> createState() => _AnimatedEntranceState();
}

class _AnimatedEntranceState extends State<AnimatedEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    final stagger = Duration(milliseconds: (widget.index.clamp(0, 8)) * 70);
    _timer = Timer(widget.delay ?? stagger, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final value = _animation.value;
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 22 * (1 - value)),
            child: Transform.scale(scale: 0.97 + 0.03 * value, child: child),
          ),
        );
      },
      child: widget.child,
    );
  }
}
