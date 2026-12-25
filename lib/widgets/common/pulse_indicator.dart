import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// An ultra-smooth, optimized real-time pulsing telemetry dot.
/// Enclosed within a [RepaintBoundary] to ensure isolated 60/120 FPS paint operations.
class RealtimePulseDot extends StatefulWidget {
  final double size;
  final Color color;
  final Color? glowColor;
  final Duration duration;

  const RealtimePulseDot({
    super.key,
    this.size = 8.0,
    this.color = AppColors.pulseGreen,
    this.glowColor,
    this.duration = const Duration(milliseconds: 1400),
  });

  @override
  State<RealtimePulseDot> createState() => _RealtimePulseDotState();
}

class _RealtimePulseDotState extends State<RealtimePulseDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.4).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.35, end: 0.9).animate(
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
    final glow = widget.glowColor ?? widget.color.withOpacity(0.35);

    final innerCore = Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: widget.color,
        boxShadow: [
          BoxShadow(
            color: widget.color.withOpacity(0.6),
            blurRadius: 4,
            spreadRadius: 1,
          ),
        ],
      ),
    );

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        child: innerCore,
        builder: (context, staticChild) {
          return SizedBox(
            width: widget.size * 2.2,
            height: widget.size * 2.2,
            child: Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Outer Pulsing Halo
                  Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Container(
                      width: widget.size * 1.8,
                      height: widget.size * 1.8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: glow.withOpacity(_fadeAnimation.value * 0.4),
                      ),
                    ),
                  ),
                  // Cached Inner Solid Core
                  staticChild!,
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Real-Time Telemetry Ticker Chip
class LiveTelemetryTicker extends StatelessWidget {
  final String label;
  final Color dotColor;
  final bool compact;

  const LiveTelemetryTicker({
    super.key,
    this.label = 'LIVE TELEMETRY STREAM',
    this.dotColor = AppColors.pulseGreen,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: dotColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: dotColor.withOpacity(0.25), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RealtimePulseDot(size: compact ? 6 : 7, color: dotColor),
          SizedBox(width: compact ? 4 : 6),
          Text(
            label,
            style: TextStyle(
              fontSize: compact ? 10 : 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: dotColor == AppColors.pulseGreen
                  ? const Color(0xFF047857) // Emerald 700
                  : dotColor,
            ),
          ),
        ],
      ),
    );
  }
}
