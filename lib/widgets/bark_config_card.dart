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

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bark 推送配置',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: barkHost,
              decoration: const InputDecoration(
                labelText: 'Bark 服务器地址',
                hintText: 'https://api.day.app',
                border: OutlineInputBorder(),
              ),
              onChanged: onHostChanged,
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: barkKey,
              decoration: const InputDecoration(
                labelText: '推送 Key',
                hintText: '输入你的 Bark Key',
                border: OutlineInputBorder(),
              ),
              onChanged: onKeyChanged,
            ),
          ],
        ),
      ),
    );
  }
}
