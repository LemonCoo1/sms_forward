import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:sms_forward/models/push_record.dart';

class PushRecordTile extends StatelessWidget {
  final PushRecord record;

  const PushRecordTile({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FCard.raw(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _StatusBadge(status: record.status),
                  const SizedBox(width: 8),
                  FBadge(
                    style: FBadgeStyle.secondary(),
                    child: Text(record.keyword),
                  ),
                  const Spacer(),
                  Text(
                    _formatTime(record.pushedAt),
                    style: typography.sm.copyWith(
                      color: colors.mutedForeground,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(FIcons.user, size: 14, color: colors.mutedForeground),
                  const SizedBox(width: 4),
                  Text(
                    record.sender,
                    style: typography.sm.copyWith(
                      color: colors.mutedForeground,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                record.body,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: typography.sm.copyWith(
                  color: colors.foreground,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    return '${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}

class _StatusBadge extends StatelessWidget {
  final PushStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (icon, style, label) = switch (status) {
      PushStatus.success => (
          FIcons.check,
          FBadgeStyle.primary(),
          '成功',
        ),
      PushStatus.failed => (
          FIcons.circleX,
          FBadgeStyle.destructive(),
          '失败',
        ),
      PushStatus.retrying => (
          FIcons.radioTower,
          FBadgeStyle.secondary(),
          '重试中',
        ),
    };

    return FBadge(
      style: style,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12),
          const SizedBox(width: 4),
          Text(label),
        ],
      ),
    );
  }
}
