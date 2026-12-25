import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Clinical SMS dispatch service using native device SMS intent (Option 1).
///
/// On mobile devices (Android / iOS), this opens the native messaging application
/// with the recipient's phone number and tailored clinical reminder text pre-filled.
/// When the user taps send in their messaging app, the SMS is transmitted
/// as a REAL cellular text message to real phones.
class SmsService {
  /// Opens the device's native SMS app with [phoneNumber] and [message].
  ///
  /// Returns `true` if the SMS client was successfully launched.
  static Future<bool> sendSms({
    required String phoneNumber,
    required String message,
  }) async {
    final cleanPhone = phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');

    // Standard SMS URI encoding
    final Uri smsUri = Uri(
      scheme: 'sms',
      path: cleanPhone,
      queryParameters: <String, String>{
        'body': message,
      },
    );

    try {
      if (await canLaunchUrl(smsUri)) {
        return await launchUrl(
          smsUri,
          mode: LaunchMode.externalApplication,
        );
      } else {
        // Fallback for devices where canLaunchUrl returns false for sms scheme
        return await launchUrl(
          smsUri,
          mode: LaunchMode.externalApplication,
        );
      }
    } catch (e) {
      debugPrint('SmsService: Failed to launch SMS client: $e');
      return false;
    }
  }

  /// Specialized clinical adherence nudge helper.
  static Future<bool> sendAdherenceNudge({
    required String phoneNumber,
    required String patientName,
    required String monitoringProgram,
    String clinicianName = 'Dr. Sarah Chen, MD',
  }) {
    final message =
        'Hello $patientName, this is $clinicianName from RemoteCare. '
        'Your daily vitals reading for the $monitoringProgram program is overdue. '
        'Please submit your reading in the RemoteCare app today.';

    return sendSms(
      phoneNumber: phoneNumber,
      message: message,
    );
  }

  /// Displays an interactive dialog allowing the clinician to enter/edit
  /// any real phone number and customize the message before launching the SMS app.
  static Future<void> promptAndSendSms({
    required BuildContext context,
    required String defaultPhone,
    required String patientName,
    required String defaultMessage,
  }) async {
    final phoneController = TextEditingController(text: defaultPhone);
    final messageController = TextEditingController(text: defaultMessage);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.sms_rounded, color: Color(0xFF0284C7)),
              const SizedBox(width: 8),
              Text('Send Real SMS', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Enter the real recipient phone number (including country code, e.g., +91 or +1):',
                  style: TextStyle(fontSize: 12, color: Colors.black87),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Recipient Phone Number',
                    hintText: '+1234567890 or +919876543210',
                    prefixIcon: Icon(Icons.phone),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Message text:',
                  style: TextStyle(fontSize: 12, color: Colors.black87),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: messageController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Enter clinical message...',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0284C7),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogCtx).pop(true),
              icon: const Icon(Icons.send_rounded, size: 16),
              label: const Text('Open Messaging App'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      final targetPhone = phoneController.text.trim();
      final targetMessage = messageController.text.trim();

      if (targetPhone.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter a valid phone number.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final launched = await sendSms(
        phoneNumber: targetPhone,
        message: targetMessage,
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(launched
                ? 'Opening SMS app for $targetPhone...'
                : 'Could not open native SMS app on this platform.'),
            backgroundColor: launched ? const Color(0xFF10B981) : Colors.orange,
          ),
        );
      }
    }

    phoneController.dispose();
    messageController.dispose();
  }

  /// Specialized clinical vitals check-in helper.
  static Future<bool> sendVitalsAlertMessage({
    required String phoneNumber,
    required String patientName,
    required String vitalType,
    required String vitalValue,
  }) {
    final message =
        'RemoteCare Notice for $patientName: A recent $vitalType measurement ($vitalValue) '
        'was flagged for clinical review. Please rest and re-measure in 15 minutes, or contact your care team if experiencing symptoms.';

    return sendSms(
      phoneNumber: phoneNumber,
      message: message,
    );
  }
}
