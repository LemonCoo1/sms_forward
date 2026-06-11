class AppSettings {
  final String barkHost;
  final String barkKey;
  final bool monitoringEnabled;

  const AppSettings({
    this.barkHost = '',
    this.barkKey = '',
    this.monitoringEnabled = false,
  });

  String get barkUrl {
    if (barkHost.isEmpty || barkKey.isEmpty) return '';
    return '$barkHost/$barkKey';
  }

  bool get isConfigured => barkHost.isNotEmpty && barkKey.isNotEmpty;

  AppSettings copyWith({
    String? barkHost,
    String? barkKey,
    bool? monitoringEnabled,
  }) {
    return AppSettings(
      barkHost: barkHost ?? this.barkHost,
      barkKey: barkKey ?? this.barkKey,
      monitoringEnabled: monitoringEnabled ?? this.monitoringEnabled,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'barkHost': barkHost,
      'barkKey': barkKey,
      'monitoringEnabled': monitoringEnabled,
    };
  }

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      barkHost: map['barkHost'] as String? ?? '',
      barkKey: map['barkKey'] as String? ?? '',
      monitoringEnabled: map['monitoringEnabled'] as bool? ?? false,
    );
  }
}
