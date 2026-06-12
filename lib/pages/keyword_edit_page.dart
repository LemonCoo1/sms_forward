import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:sms_forward/models/keyword.dart';
import 'package:sms_forward/providers/keyword_provider.dart';

class KeywordEditPage extends ConsumerStatefulWidget {
  final Keyword? keyword;

  const KeywordEditPage({super.key, this.keyword});

  @override
  ConsumerState<KeywordEditPage> createState() => _KeywordEditPageState();
}

class _KeywordEditPageState extends ConsumerState<KeywordEditPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _patternController;

  bool get isEditing => widget.keyword != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.keyword?.name ?? '');
    _patternController = TextEditingController(text: widget.keyword?.pattern ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _patternController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;

    return FScaffold(
      header: FHeader.nested(
        title: Text(isEditing ? '编辑关键字' : '添加关键字'),
        prefixes: [
          FHeaderAction.back(onPress: () => Navigator.pop(context)),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FCard.raw(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '关键字信息',
                      style: typography.lg.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colors.foreground,
                      ),
                    ),
                    const SizedBox(height: 20),
                    FTextFormField(
                      label: const Text('名称'),
                      hint: '例如：违停通知',
                      control: FTextFieldControl.managed(
                        controller: _nameController,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return '请输入名称';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    FTextFormField(
                      label: const Text('匹配文本'),
                      hint: '例如：违停',
                      control: FTextFieldControl.managed(
                        controller: _patternController,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return '请输入匹配文本';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              '短信内容包含"匹配文本"时将触发推送',
              style: typography.sm.copyWith(color: colors.mutedForeground),
            ),
          ),
          const SizedBox(height: 24),
          FButton(
            onPress: _save,
            prefix: Icon(isEditing ? FIcons.check : FIcons.plus),
            child: Text(isEditing ? '保存' : '添加'),
          ),
        ],
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final pattern = _patternController.text.trim();

    if (isEditing) {
      ref.read(keywordProvider.notifier).update(
            widget.keyword!.copyWith(name: name, pattern: pattern),
          );
    } else {
      ref.read(keywordProvider.notifier).add(name, pattern);
    }

    Navigator.pop(context);
  }
}
