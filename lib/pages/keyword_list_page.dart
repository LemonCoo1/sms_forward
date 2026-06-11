import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sms_forward/models/keyword.dart';
import 'package:sms_forward/pages/keyword_edit_page.dart';
import 'package:sms_forward/providers/keyword_provider.dart';

class KeywordListPage extends ConsumerWidget {
  const KeywordListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keywords = ref.watch(keywordProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('关键字管理'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _navigateToEdit(context, null),
          ),
        ],
      ),
      body: keywords.isEmpty
          ? const Center(
              child: Text(
                '暂无关键字，点击右上角添加',
                style: TextStyle(color: Colors.grey),
              ),
            )
          : ListView.builder(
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
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除关键字'),
        content: Text('确定删除"${keyword.name}"？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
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
    return ListTile(
      title: Text(keyword.name),
      subtitle: Text(keyword.pattern),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Switch(
            value: keyword.enabled,
            onChanged: onToggle,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: onDelete,
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}
