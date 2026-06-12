import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

class MonitoringSwitchCard extends StatelessWidget {
  final bool isMonitoring;
  final int enabledKeywordCount;
  final ValueChanged<bool> onToggle;

  const MonitoringSwitchCard({
    super.key,
    required this.isMonitoring,
    required this.enabledKeywordCount,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final activeColor = colors.primary;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: isMonitoring
            ? LinearGradient(
                colors: [
                  activeColor.withValues(alpha: 0.12),
                  activeColor.withValues(alpha: 0.04),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        border: Border.all(
          color: isMonitoring
              ? activeColor.withValues(alpha: 0.3)
              : colors.border,
          width: isMonitoring ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Column(
          children: [
            _StatusIndicator(isMonitoring: isMonitoring, color: activeColor),
            const SizedBox(height: 16),
            Text(
              isMonitoring ? '监控中' : '已暂停',
              style: context.theme.typography.xl2.copyWith(
                fontWeight: FontWeight.w600,
                color: isMonitoring ? activeColor : colors.mutedForeground,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '已启用 $enabledKeywordCount 个关键字',
              style: context.theme.typography.sm.copyWith(
                color: colors.mutedForeground,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 200,
              child: FButton(
                onPress: () => onToggle(!isMonitoring),
                style: isMonitoring ? FButtonStyle.outline() : FButtonStyle.primary(),
                prefix: Icon(isMonitoring ? FIcons.pause : FIcons.play),
                child: Text(isMonitoring ? '暂停监控' : '开始监控'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusIndicator extends StatefulWidget {
  final bool isMonitoring;
  final Color color;

  const _StatusIndicator({required this.isMonitoring, required this.color});

  @override
  State<_StatusIndicator> createState() => _StatusIndicatorState();
}

class _StatusIndicatorState extends State<_StatusIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    if (widget.isMonitoring) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(_StatusIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isMonitoring && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isMonitoring && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;

    return SizedBox(
      width: 72,
      height: 72,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: _PulsePainter(
              progress: _controller.value,
              isMonitoring: widget.isMonitoring,
              color: widget.color,
            ),
            child: child,
          );
        },
        child: Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: widget.isMonitoring ? widget.color : colors.muted,
            shape: BoxShape.circle,
          ),
          child: Icon(
            widget.isMonitoring
                ? FIcons.bellRing
                : FIcons.bellOff,
            color: widget.isMonitoring
                ? colors.primaryForeground
                : colors.mutedForeground,
            size: 22,
          ),
        ),
      ),
    );
  }
}

class _PulsePainter extends CustomPainter {
  final double progress;
  final bool isMonitoring;
  final Color color;

  _PulsePainter({
    required this.progress,
    required this.isMonitoring,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (!isMonitoring) return;

    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    for (int i = 0; i < 3; i++) {
      final offset = i * 0.33;
      final t = (progress + offset) % 1.0;
      final radius = maxRadius * (0.4 + t * 0.6);
      final opacity = (1.0 - t) * 0.25;

      final paint = Paint()
        ..color = color.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_PulsePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isMonitoring != isMonitoring;
}
