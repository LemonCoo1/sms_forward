import 'dart:async';
import 'dart:io';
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
    if (!Platform.isAndroid) return;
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
                if (Platform.isAndroid) {
                  final hasPermission = await _checkSmsPermission();
                  if (!mounted) return;
                  if (!hasPermission) {
                    messenger.showSnackBar(
                      const SnackBar(content: Text('请授予短信读取权限')),
                    );
                    return;
                  }
                }
              }
              ref.read(settingsProvider.notifier).toggleMonitoring(value);
            },
          ),
          const SizedBox(height: 20),
          _buildSectionHeader(context, '推送配置'),
          const SizedBox(height: 8),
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
          const SizedBox(height: 20),
          _buildSectionHeader(context, '快捷操作'),
          const SizedBox(height: 8),
          _QuickActionCard(
            icon: Icons.key_rounded,
            title: '关键字管理',
            subtitle: '当前 $enabledCount 个已启用',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const KeywordListPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: colorScheme.onPrimaryContainer, size: 22),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
