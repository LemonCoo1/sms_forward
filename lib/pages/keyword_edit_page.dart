import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? '编辑关键字' : '添加关键字'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: '名称',
                  hintText: '例如：违停通知',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return '请输入名称';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _patternController,
                decoration: const InputDecoration(
                  labelText: '匹配文本',
                  hintText: '例如：违停',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return '请输入匹配文本';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _save,
                  child: Text(isEditing ? '保存' : '添加'),
                ),
              ),
            ],
          ),
        ),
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
