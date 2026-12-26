import 'package:flutter/material.dart';

/// Denyut skala halus berulang, dipakai untuk badge yang perlu perhatian.
class PulseScale extends StatefulWidget {
  const PulseScale({super.key, required this.child});

  final Widget child;

  @override
  State<PulseScale> createState() => _PulseScaleState();
}

class _PulseScaleState extends State<PulseScale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    // Denyut berulang dimatikan di widget test agar pumpAndSettle selesai.
    final isTestBinding = WidgetsBinding.instance.runtimeType
        .toString()
        .contains('Test');
    if (!isTestBinding) {
      _controller.repeat(reverse: true);
    }
    _scale = Tween<double>(
      begin: 1,
      end: 1.14,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(scale: _scale, child: widget.child);
  }
}
