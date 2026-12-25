class AppStrings {
  AppStrings._();

  // App Meta
  static const String appName = 'RemoteCare';
  static const String appTagline = 'Remote Patient Monitoring & Care Operations';
  static const String appVersion = 'v1.0.0 (Phase 1 POC)';

  // Safety & Clinical Disclaimers (MANDATORY REGULATORY PHRASING)
  static const String clinicalSafetyNotice =
      'RemoteCare is an automated monitoring-support platform. It does not provide medical diagnoses or make autonomous clinical treatment decisions.';
  static const String safetyDisclaimer = clinicalSafetyNotice;
  static const String monitoringSignalNotice =
      'This is an automated monitoring signal and not a medical diagnosis. Clinical review is required.';
  static const String concerningSignalGuidance =
      'This automated monitoring signal should be reviewed by your healthcare team.';
  static const String changeDetected = 'Meaningful change detected';
  static const String requiresClinicalReview = 'REQUIRES CLINICAL REVIEW';
  static const String monitoringSignalDetected = 'Monitoring Signal Detected';
  static const String readingSubmittedSuccess = 'Reading submitted successfully.';

  // Demo Credentials
  static const String demoPatientEmail = 'patient@remotecare.demo';
  static const String demoClinicianEmail = 'clinician@remotecare.demo';
  static const String demoPassword = 'demo123';

  // Role Names
  static const String rolePatient = 'Patient';
  static const String roleHealthcare = 'Healthcare Team';

  // Status Names
  static const String statusNormal = 'Normal';
  static const String statusAttention = 'Attention';
  static const String statusConcerning = 'Concerning';
  static const String statusRequiresReview = 'Requires Review';
}
