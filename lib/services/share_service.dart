import 'package:flutter/services.dart';
import '../main.dart';

/// Secure clinical sharing service supporting Android system intent chooser
/// with automatic clipboard fallback.
class ShareService {
  ShareService._();

  static const MethodChannel _channel =
      MethodChannel('com.remotecare.app/share');

  /// Invokes Android native ACTION_SEND intent to trigger the system share sheet.
  /// Falls back to system Clipboard if platform channel is unavailable.
  static Future<bool> shareText({
    required String text,
    String? subject,
    String? chooserTitle,
  }) async {
    // Suppress HIPAA auto-logout while native Android Share dialog is presented
    RemoteCareApp.suppressNextAutoLogout = true;

    try {
      final bool? result = await _channel.invokeMethod<bool>('shareText', {
        'text': text,
        'subject': subject ?? 'RemoteCare Clinical RPM Report',
        'title': chooserTitle ?? 'Share Clinical Report',
      });
      return result ?? true;
    } on MissingPluginException {
      // Fallback for tests or unsupported environments
      await Clipboard.setData(ClipboardData(text: text));
      return false;
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
      return false;
    }
  }

  /// Copies clinical text to system clipboard
  static Future<void> copyToClipboard(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
  }
}
