import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sms_forward/pages/home_page.dart';
import 'package:sms_forward/pages/history_page.dart';
import 'package:sms_forward/pages/test_page.dart';
import 'package:sms_forward/providers/sms_processor_provider.dart';

class SmsForwardApp extends ConsumerStatefulWidget {
  const SmsForwardApp({super.key});

  @override
  ConsumerState<SmsForwardApp> createState() => _SmsForwardAppState();
}

class _SmsForwardAppState extends ConsumerState<SmsForwardApp> {
  static const _channel = MethodChannel('com.example.sms_forward/url');

  @override
  void initState() {
    super.initState();
    _channel.setMethodCallHandler(_handleMethodCall);
  }

  Future<void> _handleMethodCall(MethodCall call) async {
    if (call.method == 'onUrlReceived') {
      final args = Map<String, String>.from(call.arguments);
      final sender = args['sender'] ?? '';
      final body = args['body'] ?? '';
      if (body.isNotEmpty) {
        await processSms(ref: ref, sender: sender, body: body);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '短信转发',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      home: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  static const _pages = <Widget>[
    HomePage(),
    HistoryPage(),
    TestPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: '首页',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: '历史',
          ),
          NavigationDestination(
            icon: Icon(Icons.science_outlined),
            selectedIcon: Icon(Icons.science),
            label: '测试',
          ),
        ],
      ),
    );
  }
}
