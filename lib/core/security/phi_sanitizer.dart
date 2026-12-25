/// Utility for sanitizing Protected Health Information (PHI) and
/// Personally Identifiable Information (PII) to prevent leakage
/// in logs, analytics, debug outputs, and error messages.
class PhiSanitizer {
  /// Masks a patient's full name: "Alex Rivera" -> "A*** R***"
  static String maskName(String? name) {
    if (name == null || name.trim().isEmpty) return 'Anonymous';
    final parts = name.trim().split(' ');
    return parts.map((part) {
      if (part.isEmpty) return '';
      if (part.length == 1) return '$part*';
      return '${part[0]}${'*' * (part.length - 1)}';
    }).join(' ');
  }

  /// Masks email addresses: "patient@remotecare.demo" -> "p***t@remotecare.demo"
  static String maskEmail(String? email) {
    if (email == null || !email.contains('@')) return '***@***.***';
    final parts = email.split('@');
    final local = parts[0];
    final domain = parts[1];

    if (local.length <= 2) {
      return '**@$domain';
    }
    return '${local[0]}${'*' * (local.length - 2)}${local[local.length - 1]}@$domain';
  }

  /// Masks Medical Record Number (MRN): "MRN-1002" -> "MRN-***2"
  static String maskMrn(String? mrn) {
    if (mrn == null || mrn.length <= 4) return 'MRN-****';
    final lastChar = mrn.substring(mrn.length - 1);
    return 'MRN-***$lastChar';
  }

  /// Masks Phone numbers: "+1 (555) 234-5678" -> "+1 (555) ***-**78"
  static String maskPhone(String? phone) {
    if (phone == null || phone.length <= 4) return '***-***-****';
    final visible = phone.substring(phone.length - 2);
    return '***-***-**$visible';
  }

  /// Sanitizes map payload by redacting known sensitive healthcare keys
  static Map<String, dynamic> sanitizeMap(Map<String, dynamic> map) {
    final sanitized = <String, dynamic>{};
    const sensitiveKeys = {
      'password',
      'token',
      'secret',
      'mrn',
      'name',
      'email',
      'phoneNumber',
      'phone',
      'address',
      'dob',
      'ssn',
      'medicalRecordNumber',
    };

    map.forEach((key, value) {
      if (sensitiveKeys.contains(key.toLowerCase())) {
        sanitized[key] = '[REDACTED_PHI]';
      } else if (value is Map<String, dynamic>) {
        sanitized[key] = sanitizeMap(value);
      } else {
        sanitized[key] = value;
      }
    });

    return sanitized;
  }
}
