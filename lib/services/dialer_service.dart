import 'package:url_launcher/url_launcher.dart';

class DialerService {
  /// Opens the phone's native dialer with [number] already typed in.
  /// Returns true if the dialer opened, false if something went wrong.
  /// The app never places the call itself; the user presses call.
  static Future<bool> openDialer(String number) async {
    final cleaned = number.trim();
    if (cleaned.isEmpty) return false;

    final uri = Uri(scheme: 'tel', path: cleaned);
    try {
      return await launchUrl(uri);
    } catch (_) {
      return false;
    }
  }
}