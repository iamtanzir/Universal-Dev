import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:url_launcher/url_launcher.dart';

/// Opens external links on every platform.
///
/// On Web the browser handles navigation itself, so `platformDefault` is used;
/// on desktop and mobile an external application is requested.
class LinkService {
  const LinkService._();

  static const String developerUrl = 'https://github.com/iamtanzir';
  static const String supportUrl = 'https://www.supportkori.com/tanzirahmed';
  static const String repoUrl = 'https://github.com/iamtanzir/Universal-Dev';

  static Future<bool> open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) return false;
    try {
      return await launchUrl(
        uri,
        mode: kIsWeb ? LaunchMode.platformDefault : LaunchMode.externalApplication,
        webOnlyWindowName: '_blank',
      );
    } catch (_) {
      return false;
    }
  }
}
