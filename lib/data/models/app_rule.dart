class AppRule {
  const AppRule({
    required this.appId,
    required this.packageName,
    required this.displayName,
    required this.enabled,
  });

  final String appId;
  final String packageName;
  final String displayName;
  final bool enabled;

  AppRule copyWith({
    String? appId,
    String? packageName,
    String? displayName,
    bool? enabled,
  }) {
    return AppRule(
      appId: appId ?? this.appId,
      packageName: packageName ?? this.packageName,
      displayName: displayName ?? this.displayName,
      enabled: enabled ?? this.enabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'appId': appId,
        'packageName': packageName,
        'displayName': displayName,
        'enabled': enabled,
      };

  factory AppRule.fromJson(Map<String, dynamic> json) => AppRule(
        appId: json['appId'] as String? ?? '',
        packageName: json['packageName'] as String? ?? '',
        displayName: json['displayName'] as String? ?? '',
        enabled: json['enabled'] as bool? ?? true,
      );
}
