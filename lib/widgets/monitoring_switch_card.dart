import 'package:flutter/material.dart';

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
    final colorScheme = Theme.of(context).colorScheme;
    final activeColor = colorScheme.primary;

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
              : colorScheme.outlineVariant,
          width: isMonitoring ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Column(
          children: [
            _StatusIndicator(isMonitoring: isMonitoring),
            const SizedBox(height: 16),
            Text(
              isMonitoring ? '监控中' : '已暂停',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isMonitoring ? activeColor : colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              '已启用 $enabledKeywordCount 个关键字',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 200,
              child: FilledButton.tonalIcon(
                onPressed: () => onToggle(!isMonitoring),
                icon: Icon(isMonitoring ? Icons.pause_rounded : Icons.play_arrow_rounded),
                label: Text(isMonitoring ? '暂停监控' : '开始监控'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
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

  const _StatusIndicator({required this.isMonitoring});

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
    final colorScheme = Theme.of(context).colorScheme;
    final activeColor = colorScheme.primary;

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
              color: activeColor,
            ),
            child: child,
          );
        },
        child: Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: widget.isMonitoring ? activeColor : colorScheme.surfaceContainerHighest,
            shape: BoxShape.circle,
          ),
          child: Icon(
            widget.isMonitoring
                ? Icons.notifications_active_rounded
                : Icons.notifications_off_rounded,
            color: widget.isMonitoring ? colorScheme.onPrimary : colorScheme.onSurfaceVariant,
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
