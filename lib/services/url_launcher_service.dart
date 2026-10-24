import 'package:url_launcher/url_launcher.dart';

/// Service that handles external URL launching.
/// Contains no UI, state, or controller logic. Called only by providers.
class UrlLauncherService {
  UrlLauncherService._();

  static final UrlLauncherService instance = UrlLauncherService._();

  /// Launches a URL in the default browser/external application.
  Future<bool> launchBrowserUrl(String urlString) async {
    final Uri uri = Uri.parse(urlString);
    if (await canLaunchUrl(uri)) {
      return await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    }
    return false;
  }
}
