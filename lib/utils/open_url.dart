import 'package:logger/logger.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens [url] in a new tab. Failures are logged, never thrown, so a blocked
/// pop-up cannot break the page.
Future<void> openUrl(String url) async {
  try {
    if (!await launchUrl(Uri.parse(url))) throw 'Could not launch $url';
  } catch (error) {
    Logger().e(error);
  }
}
