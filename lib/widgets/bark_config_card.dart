import 'package:flutter/material.dart';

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
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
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
                        ? colorScheme.primaryContainer
                        : colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _isConfigured
                        ? Icons.cell_tower_rounded
                        : Icons.cell_tower_outlined,
                    size: 20,
                    color: _isConfigured
                        ? colorScheme.onPrimaryContainer
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bark 推送配置',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _isConfigured ? '已配置' : '未配置',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: _isConfigured
                                  ? colorScheme.primary
                                  : colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _isConfigured ? colorScheme.primary : colorScheme.outlineVariant,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextFormField(
              initialValue: barkHost,
              decoration: const InputDecoration(
                labelText: 'Bark 服务器地址',
                hintText: 'https://api.day.app',
                prefixIcon: Icon(Icons.dns_outlined, size: 20),
              ),
              onChanged: onHostChanged,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: barkKey,
              decoration: const InputDecoration(
                labelText: '推送 Key',
                hintText: '输入你的 Bark Key',
                prefixIcon: Icon(Icons.vpn_key_outlined, size: 20),
              ),
              onChanged: onKeyChanged,
            ),
          ],
        ),
      ),
    );
  }
}
