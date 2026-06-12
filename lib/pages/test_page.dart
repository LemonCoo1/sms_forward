import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sms_forward/providers/keyword_provider.dart';
import 'package:sms_forward/providers/settings_provider.dart';
import 'package:sms_forward/providers/sms_processor_provider.dart';

class TestPage extends ConsumerStatefulWidget {
  const TestPage({super.key});

  @override
  ConsumerState<TestPage> createState() => _TestPageState();
}

class _TestPageState extends ConsumerState<TestPage> {
  final _bodyController = TextEditingController();
  final _senderController = TextEditingController(text: '12123');
  _TestResult? _testResult;
  bool _isLoading = false;

  @override
  void dispose() {
    _bodyController.dispose();
    _senderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('推送测试')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader(context, '模拟短信'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextFormField(
                    controller: _senderController,
                    decoration: const InputDecoration(
                      labelText: '发件人',
                      hintText: '12123',
                      prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _bodyController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: '短信内容',
                      hintText: '输入一条短信内容进行测试',
                      alignLabelWithHint: true,
                      prefixIcon: Padding(
                        padding: EdgeInsets.only(bottom: 56),
                        child: Icon(Icons.message_outlined, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isLoading ? null : _testMatch,
                  icon: const Icon(Icons.search_rounded, size: 20),
                  label: const Text('测试匹配'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _isLoading ? null : _testPush,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded, size: 20),
                  label: Text(_isLoading ? '发送中...' : '测试推送'),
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
          if (_testResult != null) ...[
            const SizedBox(height: 20),
            _buildResultCard(context),
          ],
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
      ),
    );
  }

  Widget _buildResultCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final result = _testResult!;

    final (backgroundColor, borderColor, icon, iconColor) = switch (result.type) {
      _ResultType.success => (
          colorScheme.primaryContainer.withValues(alpha: 0.3),
          colorScheme.primary.withValues(alpha: 0.3),
          Icons.check_circle_rounded,
          colorScheme.primary,
        ),
      _ResultType.error => (
          colorScheme.errorContainer.withValues(alpha: 0.3),
          colorScheme.error.withValues(alpha: 0.3),
          Icons.error_rounded,
          colorScheme.error,
        ),
      _ResultType.info => (
          colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          colorScheme.outlineVariant,
          Icons.info_rounded,
          colorScheme.onSurfaceVariant,
        ),
    };

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                result.message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface,
                      height: 1.5,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _testMatch() {
    final body = _bodyController.text.trim();
    if (body.isEmpty) {
      setState(() => _testResult = const _TestResult(_ResultType.error, '请输入短信内容'));
      return;
    }

    final keywords = ref.read(keywordProvider);
    final matchService = ref.read(smsMatchServiceProvider);
    final matched = matchService.matchKeywords(body, keywords);

    setState(() {
      if (matched != null) {
        _testResult = _TestResult(
          _ResultType.success,
          '命中关键字: ${matched.name}\n匹配文本: ${matched.pattern}',
        );
      } else {
        _testResult = const _TestResult(_ResultType.info, '未命中任何关键字');
      }
    });
  }

  Future<void> _testPush() async {
    final body = _bodyController.text.trim();
    if (body.isEmpty) {
      setState(() => _testResult = const _TestResult(_ResultType.error, '请输入短信内容'));
      return;
    }

    final settings = ref.read(settingsProvider);
    if (!settings.isConfigured) {
      setState(() => _testResult = const _TestResult(_ResultType.error, '请先配置 Bark 推送地址'));
      return;
    }

    setState(() {
      _isLoading = true;
      _testResult = null;
    });

    final sender = _senderController.text.trim();
    final result = await processSms(
      ref: ref,
      sender: sender.isEmpty ? '测试' : sender,
      body: body,
    );

    setState(() {
      _isLoading = false;
      if (result != null) {
        _testResult = _TestResult(
          _ResultType.success,
          '命中关键字: $result\n已发送 Bark 推送\n请检查是否收到通知',
        );
      } else {
        _testResult = const _TestResult(_ResultType.info, '未命中任何关键字，未推送');
      }
    });
  }
}

enum _ResultType { success, error, info }

class _TestResult {
  final _ResultType type;
  final String message;

  const _TestResult(this.type, this.message);
}
