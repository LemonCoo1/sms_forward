import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:sms_forward/models/keyword.dart';
import 'package:sms_forward/pages/keyword_edit_page.dart';
import 'package:sms_forward/providers/keyword_provider.dart';

class KeywordListPage extends ConsumerWidget {
  const KeywordListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keywords = ref.watch(keywordProvider);

    return FScaffold(
      header: FHeader.nested(
        title: const Text('关键字管理'),
        prefixes: [
          FHeaderAction.back(onPress: () => Navigator.pop(context)),
        ],
        suffixes: [
          FHeaderAction(
            icon: Icon(FIcons.plus),
            onPress: () => _navigateToEdit(context, null),
          ),
        ],
      ),
      child: keywords.isEmpty
          ? _EmptyState(onAdd: () => _navigateToEdit(context, null))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
              itemCount: keywords.length,
              itemBuilder: (context, index) {
                final keyword = keywords[index];
                return _KeywordTile(
                  keyword: keyword,
                  onToggle: (enabled) {
                    ref.read(keywordProvider.notifier).toggle(keyword.id, enabled);
                  },
                  onTap: () => _navigateToEdit(context, keyword),
                  onDelete: () => _confirmDelete(context, ref, keyword),
                );
              },
            ),
    );
  }

  void _navigateToEdit(BuildContext context, Keyword? keyword) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => KeywordEditPage(keyword: keyword),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, Keyword keyword) {
    showFDialog(
      context: context,
      builder: (context, style, animation) => FDialog(
        title: const Text('删除关键字'),
        body: Text('确定删除"${keyword.name}"？'),
        actions: [
          FButton(
            style: FButtonStyle.ghost(),
            onPress: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          FButton(
            style: FButtonStyle.destructive(),
            onPress: () {
              ref.read(keywordProvider.notifier).remove(keyword.id);
              Navigator.pop(context);
            },
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyState({required this.onAdd});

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
                FIcons.keyRound,
                size: 48,
                color: colors.primary.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              '暂无关键字',
              style: typography.xl2.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              '添加关键字后，匹配到的短信将自动推送',
              textAlign: TextAlign.center,
              style: typography.sm.copyWith(color: colors.mutedForeground),
            ),
            const SizedBox(height: 24),
            FButton(
              onPress: onAdd,
              prefix: Icon(FIcons.plus),
              child: const Text('添加关键字'),
            ),
          ],
        ),
      ),
    );
  }
}

class _KeywordTile extends StatelessWidget {
  final Keyword keyword;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _KeywordTile({
    required this.keyword,
    required this.onToggle,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FCard.raw(
        child: FTile(
          title: Text(keyword.name),
          subtitle: Text(
            keyword.pattern,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          prefix: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: keyword.enabled
                  ? colors.primary.withValues(alpha: 0.1)
                  : colors.muted,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              FIcons.pencil,
              size: 18,
              color: keyword.enabled
                  ? colors.primary
                  : colors.mutedForeground,
            ),
          ),
          details: FSwitch(
            value: keyword.enabled,
            onChange: onToggle,
          ),
          suffix: FButton.icon(
            style: FButtonStyle.destructive(),
            onPress: onDelete,
            child: Icon(FIcons.trash2, size: 18),
          ),
          onPress: onTap,
        ),
      ),
    );
  }
}
