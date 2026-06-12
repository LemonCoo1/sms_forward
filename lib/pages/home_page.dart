import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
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

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final keywords = ref.watch(keywordProvider);
    final enabledCount = keywords.where((k) => k.enabled).length;
    final colors = context.theme.colors;
    final typography = context.theme.typography;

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

    return ListView(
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
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            '推送配置',
            style: typography.sm.copyWith(
              color: colors.mutedForeground,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),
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
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            '快捷操作',
            style: typography.sm.copyWith(
              color: colors.mutedForeground,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(height: 8),
        FCard.raw(
          child: FTile(
            title: Text('关键字管理'),
            subtitle: Text('当前 $enabledCount 个已启用'),
            prefix: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(FIcons.keyRound, color: colors.primary, size: 22),
            ),
            suffix: Icon(FIcons.chevronRight, color: colors.mutedForeground),
            onPress: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const KeywordListPage()),
              );
            },
          ),
        ),
      ],
    );
  }
}
