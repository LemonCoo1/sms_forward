import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sms_forward/pages/keyword_list_page.dart';
import 'package:sms_forward/providers/keyword_provider.dart';
import 'package:sms_forward/providers/settings_provider.dart';
import 'package:sms_forward/widgets/bark_config_card.dart';
import 'package:sms_forward/widgets/monitoring_switch_card.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final keywords = ref.watch(keywordProvider);
    final enabledCount = keywords.where((k) => k.enabled).length;

    return Scaffold(
      appBar: AppBar(title: const Text('短信转发')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MonitoringSwitchCard(
            isMonitoring: settings.monitoringEnabled,
            enabledKeywordCount: enabledCount,
            onToggle: (value) {
              if (value && !settings.isConfigured) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('请先配置 Bark 推送地址')),
                );
                return;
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
