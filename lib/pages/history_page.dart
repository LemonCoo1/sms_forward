import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:sms_forward/providers/push_record_provider.dart';
import 'package:sms_forward/widgets/push_record_tile.dart';

class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(pushRecordProvider);

    return records.isEmpty
        ? _EmptyHistory()
        : Column(
            children: [
              if (records.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(
                    children: [
                      Text(
                        '${records.length} 条记录',
                        style: context.theme.typography.sm.copyWith(
                          color: context.theme.colors.mutedForeground,
                        ),
                      ),
                      const Spacer(),
                      FButton(
                        style: FButtonStyle.destructive(),
                        onPress: () => _confirmClear(context, ref),
                        child: const Text('清空'),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  itemCount: records.length,
                  itemBuilder: (context, index) {
                    return PushRecordTile(record: records[index]);
                  },
                ),
              ),
            ],
          );
  }

  void _confirmClear(BuildContext context, WidgetRef ref) {
    showFDialog(
      context: context,
      builder: (context, style, animation) => FDialog(
        title: const Text('清空历史'),
        body: const Text('确定清空所有推送记录？'),
        actions: [
          FButton(
            style: FButtonStyle.ghost(),
            onPress: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          FButton(
            style: FButtonStyle.destructive(),
            onPress: () {
              ref.read(pushRecordProvider.notifier).clearAll();
              Navigator.pop(context);
            },
            child: const Text('清空'),
          ),
        ],
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                FIcons.clock,
                size: 48,
                color: colors.primary.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              '暂无推送记录',
              style: typography.xl2.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              '短信匹配关键字后将自动推送',
              style: typography.sm.copyWith(color: colors.mutedForeground),
            ),
          ],
        ),
      ),
    );
  }
}
