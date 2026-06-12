import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

class BarkConfigCard extends StatelessWidget {
  final String barkHost;
  final String barkKey;
  final ValueChanged<String> onHostChanged;
  final ValueChanged<String> onKeyChanged;

  const BarkConfigCard({
    super.key,
    required this.barkHost,
    required this.barkKey,
    required this.onHostChanged,
    required this.onKeyChanged,
  });

  bool get _isConfigured => barkHost.isNotEmpty && barkKey.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.colors;
    final typography = context.theme.typography;

    return FCard.raw(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _isConfigured
                        ? colors.primary.withValues(alpha: 0.1)
                        : colors.muted,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _isConfigured ? FIcons.radioTower : FIcons.radio,
                    size: 20,
                    color: _isConfigured
                        ? colors.primary
                        : colors.mutedForeground,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bark 推送配置',
                        style: typography.lg.copyWith(
                          fontWeight: FontWeight.w600,
                          color: colors.foreground,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _isConfigured ? '已配置' : '未配置',
                        style: typography.sm.copyWith(
                          color: _isConfigured
                              ? colors.primary
                              : colors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _isConfigured ? colors.primary : colors.border,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            FTextField(
              label: const Text('Bark 服务器地址'),
              hint: 'https://api.day.app',
              control: FTextFieldControl.managed(
                initial: TextEditingValue(text: barkHost),
                onChange: (value) => onHostChanged(value.text),
              ),
            ),
            const SizedBox(height: 12),
            FTextField(
              label: const Text('推送 Key'),
              hint: '输入你的 Bark Key',
              control: FTextFieldControl.managed(
                initial: TextEditingValue(text: barkKey),
                onChange: (value) => onKeyChanged(value.text),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
