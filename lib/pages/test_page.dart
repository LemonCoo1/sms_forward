import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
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
    final colors = context.theme.colors;
    final typography = context.theme.typography;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            '模拟短信',
            style: typography.sm.copyWith(
              color: colors.mutedForeground,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(height: 8),
        FCard.raw(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                FTextField(
                  label: const Text('发件人'),
                  hint: '12123',
                  control: FTextFieldControl.managed(
                    controller: _senderController,
                  ),
                ),
                const SizedBox(height: 12),
                FTextField.multiline(
                  label: const Text('短信内容'),
                  hint: '输入一条短信内容进行测试',
                  control: FTextFieldControl.managed(
                    controller: _bodyController,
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
              child: FButton(
                onPress: _isLoading ? null : _testMatch,
                style: FButtonStyle.outline(),
                prefix: Icon(FIcons.search),
                child: const Text('测试匹配'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FButton(
                onPress: _isLoading ? null : _testPush,
                prefix: _isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(FIcons.send),
                child: Text(_isLoading ? '发送中...' : '测试推送'),
              ),
            ),
          ],
        ),
        if (_testResult != null) ...[
          const SizedBox(height: 20),
          _buildResultCard(context),
        ],
      ],
    );
  }

  Widget _buildResultCard(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;
    final result = _testResult!;

    final (backgroundColor, borderColor, icon, iconColor) = switch (result.type) {
      _ResultType.success => (
          colors.primary.withValues(alpha: 0.08),
          colors.primary.withValues(alpha: 0.3),
          FIcons.check,
          colors.primary,
        ),
      _ResultType.error => (
          colors.destructive.withValues(alpha: 0.08),
          colors.destructive.withValues(alpha: 0.3),
          FIcons.circleX,
          colors.destructive,
        ),
      _ResultType.info => (
          colors.muted,
          colors.border,
          FIcons.info,
          colors.mutedForeground,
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
                style: typography.sm.copyWith(
                  color: colors.foreground,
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
