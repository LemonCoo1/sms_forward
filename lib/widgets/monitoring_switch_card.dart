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

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              isMonitoring ? Icons.notifications_active : Icons.notifications_off,
              size: 48,
              color: isMonitoring ? colorScheme.primary : colorScheme.outline,
            ),
            const SizedBox(height: 12),
            Text(
              isMonitoring ? '监控中' : '已暂停',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: isMonitoring ? colorScheme.primary : colorScheme.outline,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              '已启用 $enabledKeywordCount 个关键字',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 16),
            Switch(
              value: isMonitoring,
              onChanged: onToggle,
            ),
          ],
        ),
      ),
    );
  }
}
