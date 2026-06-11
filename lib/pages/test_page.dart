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
  String? _testResult;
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
          TextFormField(
            controller: _senderController,
            decoration: const InputDecoration(
              labelText: '模拟发件人',
              hintText: '12123',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _bodyController,
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: '模拟短信内容',
              hintText: '输入一条短信内容进行测试',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _isLoading ? null : _testMatch,
                  child: const Text('测试匹配'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _isLoading ? null : _testPush,
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('测试推送'),
                ),
              ),
            ],
          ),
          if (_testResult != null) ...[
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '测试结果',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(_testResult!),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _testMatch() {
    final body = _bodyController.text.trim();
    if (body.isEmpty) {
      setState(() => _testResult = '请输入短信内容');
      return;
    }

    final keywords = ref.read(keywordProvider);
    final matchService = ref.read(smsMatchServiceProvider);
    final matched = matchService.matchKeywords(body, keywords);

    setState(() {
      if (matched != null) {
        _testResult = '✓ 命中关键字: ${matched.name}\n匹配文本: ${matched.pattern}';
      } else {
        _testResult = '✗ 未命中任何关键字';
      }
    });
  }

  Future<void> _testPush() async {
    final body = _bodyController.text.trim();
    if (body.isEmpty) {
      setState(() => _testResult = '请输入短信内容');
      return;
    }

    final settings = ref.read(settingsProvider);
    if (!settings.isConfigured) {
      setState(() => _testResult = '✗ 请先配置 Bark 推送地址');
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
        _testResult = '✓ 命中关键字: $result\n已发送 Bark 推送\n请检查是否收到通知';
      } else {
        _testResult = '✗ 未命中任何关键字，未推送';
      }
    });
  }
}
