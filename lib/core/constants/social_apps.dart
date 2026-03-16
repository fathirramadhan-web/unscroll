import 'package:flutter/material.dart';

class SocialAppDefinition {
  const SocialAppDefinition({
    required this.id,
    required this.name,
    required this.primaryPackage,
    required this.allPackages,
    required this.assetPath,
    required this.accentColor,
  });

  final String id;
  final String name;
  final String primaryPackage;
  final List<String> allPackages;
  final String assetPath;
  final Color accentColor;
}

class SocialApps {
  const SocialApps._();

  static const List<SocialAppDefinition> all = [
    SocialAppDefinition(
      id: 'instagram',
      name: 'Instagram',
      primaryPackage: 'com.instagram.android',
      allPackages: ['com.instagram.android'],
      assetPath: 'assets/images/apps/instagram.png',
      accentColor: Color(0xFFE1306C),
    ),
    SocialAppDefinition(
      id: 'tiktok',
      name: 'TikTok',
      primaryPackage: 'com.zhiliaoapp.musically',
      allPackages: [
        'com.zhiliaoapp.musically',
        'com.ss.android.ugc.trill',
      ],
      assetPath: 'assets/images/apps/tiktok.png',
      accentColor: Color(0xFF25F4EE),
    ),
    SocialAppDefinition(
      id: 'youtube',
      name: 'YouTube',
      primaryPackage: 'com.google.android.youtube',
      allPackages: [
        'com.google.android.youtube',
        'app.revanced.android.youtube',
        'app.rvx.android.youtube',
        'app.morphe.android.youtube',
        'com.vanced.android.youtube',
      ],
      assetPath: 'assets/images/apps/youtube.png',
      accentColor: Color(0xFFFF0033),
    ),
    SocialAppDefinition(
      id: 'x',
      name: 'X',
      primaryPackage: 'com.twitter.android',
      allPackages: ['com.twitter.android'],
      assetPath: 'assets/images/apps/x.png',
      accentColor: Color(0xFF94A3B8),
    ),
    SocialAppDefinition(
      id: 'facebook',
      name: 'Facebook',
      primaryPackage: 'com.facebook.katana',
      allPackages: ['com.facebook.katana'],
      assetPath: 'assets/images/apps/facebook.png',
      accentColor: Color(0xFF1877F2),
    ),
  ];

  static SocialAppDefinition? findByPackage(String packageName) {
    for (final app in all) {
      if (app.allPackages.contains(packageName) || app.id == packageName) {
        return app;
      }
    }
    return null;
  }
}
