import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sms_forward/pages/keyword_list_page.dart';
import 'package:sms_forward/providers/keyword_provider.dart';
import 'package:sms_forward/providers/settings_provider.dart';
import 'package:sms_forward/providers/sms_processor_provider.dart';
import 'package:sms_forward/widgets/bark_config_card.dart';
import 'package:sms_forward/widgets/monitoring_switch_card.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  StreamSubscription<Map<String, String>>? _smsSubscription;

  @override
  void dispose() {
    _smsSubscription?.cancel();
    super.dispose();
  }

  Future<bool> _checkSmsPermission() async {
    try {
      const channel = MethodChannel('com.example.sms_forward/sms');
      final granted = await channel.invokeMethod<bool>('checkPermission') ?? false;
      return granted;
    } catch (e) {
      return false;
    }
  }

  void _startListening() {
    _smsSubscription?.cancel();
    _smsSubscription = startSmsListening(
      ref: ref,
      onMatched: (keywordName) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('命中关键字: $keywordName，已推送')),
          );
        }
      },
    );
  }

  void _stopListening() {
    _smsSubscription?.cancel();
    _smsSubscription = null;
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final keywords = ref.watch(keywordProvider);
    final enabledCount = keywords.where((k) => k.enabled).length;

    ref.listen<bool>(
      settingsProvider.select((s) => s.monitoringEnabled),
      (previous, next) {
        if (next) {
          _startListening();
        } else {
          _stopListening();
        }
      },
    );

    return Scaffold(
      appBar: AppBar(title: const Text('短信转发')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MonitoringSwitchCard(
            isMonitoring: settings.monitoringEnabled,
            enabledKeywordCount: enabledCount,
            onToggle: (value) async {
              if (value && !settings.isConfigured) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('请先配置 Bark 推送地址')),
                );
                return;
              }
              if (value) {
                final messenger = ScaffoldMessenger.of(context);
                final hasPermission = await _checkSmsPermission();
                if (!mounted) return;
                if (!hasPermission) {
                  messenger.showSnackBar(
                    const SnackBar(content: Text('请授予短信读取权限')),
                  );
                  return;
                }
              }
              ref.read(settingsProvider.notifier).toggleMonitoring(value);
            },
          ),
          const SizedBox(height: 16),
          BarkConfigCard(
            barkHost: settings.barkHost,
            barkKey: settings.barkKey,
            onHostChanged: (value) {
              ref.read(settingsProvider.notifier).updateBarkHost(value);
            },
            onKeyChanged: (value) {
              ref.read(settingsProvider.notifier).updateBarkKey(value);
            },
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.list),
              title: const Text('关键字管理'),
              subtitle: Text('当前 $enabledCount 个已启用'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const KeywordListPage()),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
