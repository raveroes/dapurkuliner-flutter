import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class LivePulseDot extends StatefulWidget {
  final double size;
  final Color color;

  const LivePulseDot({
    super.key,
    this.size = 8,
    this.color = AppColors.success,
  });

  @override
  State<LivePulseDot> createState() => _LivePulseDotState();
}

class _LivePulseDotState extends State<LivePulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.35, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        return Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: widget.color.withValues(alpha: 0.5 + (_pulse.value * 0.5)),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: _pulse.value * 0.55),
                blurRadius: 6 * _pulse.value,
                spreadRadius: 2 * _pulse.value,
              ),
            ],
          ),
        );
      },
    );
  }
}
