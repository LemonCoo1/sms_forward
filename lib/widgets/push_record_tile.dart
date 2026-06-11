import 'package:flutter/material.dart';
import 'package:sms_forward/models/push_record.dart';

class PushRecordTile extends StatelessWidget {
  final PushRecord record;

  const PushRecordTile({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _statusIcon,
                size: 16,
                color: _statusColor(colorScheme),
              ),
              const SizedBox(width: 8),
              Text(
                _formatTime(record.pushedAt),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  record.keyword,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '发件人: ${record.sender}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 2),
          Text(
            record.body,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const Divider(height: 24),
        ],
      ),
    );
  }

  IconData get _statusIcon {
    switch (record.status) {
      case PushStatus.success:
        return Icons.check_circle;
      case PushStatus.failed:
        return Icons.error;
      case PushStatus.retrying:
        return Icons.refresh;
    }
  }

  Color _statusColor(ColorScheme colorScheme) {
    switch (record.status) {
      case PushStatus.success:
        return colorScheme.primary;
      case PushStatus.failed:
        return colorScheme.error;
      case PushStatus.retrying:
        return colorScheme.tertiary;
    }
  }

  String _formatTime(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
