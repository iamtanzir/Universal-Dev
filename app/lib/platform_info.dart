import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Human-readable name of the platform this build is running on.
String get platformLabel {
  if (kIsWeb) return 'Web';
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      return 'Android';
    case TargetPlatform.iOS:
      return 'iOS';
    case TargetPlatform.macOS:
      return 'macOS';
    case TargetPlatform.windows:
      return 'Windows';
    case TargetPlatform.linux:
      return 'Linux';
    case TargetPlatform.fuchsia:
      return 'Fuchsia';
  }
}

/// Emoji used in the platform chip.
String get platformEmoji {
  if (kIsWeb) return '🌐';
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      return '🤖';
    case TargetPlatform.iOS:
      return '';
    case TargetPlatform.macOS:
      return '🖥️';
    case TargetPlatform.windows:
      return '🪟';
    case TargetPlatform.linux:
      return '🐧';
    case TargetPlatform.fuchsia:
      return '🔷';
  }
}
