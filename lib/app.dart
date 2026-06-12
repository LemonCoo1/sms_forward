import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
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
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF0891B2),
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFF0891B2),
        useMaterial3: true,
        brightness: Brightness.dark,
      ),
      builder: (context, child) {
        final brightness = Theme.of(context).brightness;
        return FTheme(
          data: brightness == Brightness.dark
              ? FThemeData(colors: FColors(
                  brightness: Brightness.dark,
                  systemOverlayStyle: SystemUiOverlayStyle.light,
                  barrier: Colors.black54,
                  background: const Color(0xFF0C0C0C),
                  foreground: const Color(0xFFFAFAFA),
                  primary: const Color(0xFF22D3EE),
                  primaryForeground: const Color(0xFF0C0C0C),
                  secondary: const Color(0xFF1E293B),
                  secondaryForeground: const Color(0xFFFAFAFA),
                  muted: const Color(0xFF1E293B),
                  mutedForeground: const Color(0xFF94A3B8),
                  destructive: const Color(0xFFEF4444),
                  destructiveForeground: const Color(0xFFFAFAFA),
                  error: const Color(0xFFEF4444),
                  errorForeground: const Color(0xFFFAFAFA),
                  border: const Color(0xFF262626),
                ))
              : FThemeData(colors: FColors(
                  brightness: Brightness.light,
                  systemOverlayStyle: SystemUiOverlayStyle.dark,
                  barrier: Colors.black54,
                  background: const Color(0xFFFAFAFA),
                  foreground: const Color(0xFF0F172A),
                  primary: const Color(0xFF0891B2),
                  primaryForeground: const Color(0xFFFFFFFF),
                  secondary: const Color(0xFFF1F5F9),
                  secondaryForeground: const Color(0xFF0F172A),
                  muted: const Color(0xFFF1F5F9),
                  mutedForeground: const Color(0xFF64748B),
                  destructive: const Color(0xFFEF4444),
                  destructiveForeground: const Color(0xFFFFFFFF),
                  error: const Color(0xFFEF4444),
                  errorForeground: const Color(0xFFFFFFFF),
                  border: const Color(0xFFE2E8F0),
                )),
          child: child!,
        );
      },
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
    return FScaffold(
      header: FHeader(
        title: Text(_currentIndex == 0 ? '短信转发' : _currentIndex == 1 ? '推送历史' : '推送测试'),
      ),
      footer: FBottomNavigationBar(
        index: _currentIndex,
        onChange: (index) {
          setState(() => _currentIndex = index);
        },
        children: const [
          FBottomNavigationBarItem(
            icon: Icon(FIcons.house),
            label: Text('首页'),
          ),
          FBottomNavigationBarItem(
            icon: Icon(FIcons.clock),
            label: Text('历史'),
          ),
          FBottomNavigationBarItem(
            icon: Icon(FIcons.flaskConical),
            label: Text('测试'),
          ),
        ],
      ),
      child: _pages[_currentIndex],
    );
  }
}
