import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  runApp(const SmsForwardApp());
}

class SmsForwardApp extends StatelessWidget {
  const SmsForwardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '短信转发',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: Center(child: Text('短信转发')),
      ),
    );
  }
}
