import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../models/consent_model.dart';
import '../../services/consent_service.dart';

class PatientConsentScreen extends StatefulWidget {
  final String patientId;
  final String patientName;

  const PatientConsentScreen({
    super.key,
    required this.patientId,
    required this.patientName,
  });

  @override
  State<PatientConsentScreen> createState() => _PatientConsentScreenState();
}

class _PatientConsentScreenState extends State<PatientConsentScreen> {
  @override
  Widget build(BuildContext context) {
    final consentService = Provider.of<ConsentService>(context);
    final consents = consentService.getConsentsForPatient(widget.patientId);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Privacy & Consent: ${widget.patientName}',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Regulatory Privacy Information Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDFA), // Soft Teal 50
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF99F6E4), width: 1.2), // Crisp Teal border
                boxShadow: const [
                  BoxShadow(color: Color(0x060D9488), blurRadius: 10, offset: Offset(0, 3)),
                ],
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.privacy_tip_rounded, color: Color(0xFF0F766E), size: 26),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'HIPAA & GDPR Patient Rights',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF115E59), // Deep Teal 800
                            letterSpacing: -0.2,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Patients retain full authority to grant or revoke telemetry monitoring, telehealth access, and caregiver permissions at any time.',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF134E4A), // High-contrast deep teal
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            const Text(
              'ACTIVE CONSENT DIRECTIVES',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Color(0xFF64748B),
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 12),

            if (consents.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'No consent records found for this patient.',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                  ),
                ),
              )
            else
              ...consents.map((c) => _buildConsentCard(context, consentService, c)),
          ],
        ),
      ),
    );
  }

  Widget _buildConsentCard(
    BuildContext context,
    ConsentService service,
    ConsentRecord consent,
  ) {
    Color badgeBg;
    Color badgeFg;
    Color badgeBorder;
    String badgeText;

    switch (consent.status) {
      case ConsentStatus.granted:
        badgeBg = const Color(0xFFECFDF5);
        badgeFg = const Color(0xFF065F46);
        badgeBorder = const Color(0xFFA7F3D0);
        badgeText = 'GRANTED';
        break;
      case ConsentStatus.revoked:
        badgeBg = const Color(0xFFFFF1F2);
        badgeFg = const Color(0xFF9F1239);
        badgeBorder = const Color(0xFFFECDD3);
        badgeText = 'REVOKED';
        break;
      case ConsentStatus.pending:
        badgeBg = const Color(0xFFFFFBEB);
        badgeFg = const Color(0xFF92400E);
        badgeBorder = const Color(0xFFFDE68A);
        badgeText = 'PENDING';
        break;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x060F172A),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  _formatConsentTitle(consent.consentType),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A), // Slate 900
                    letterSpacing: -0.2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: badgeBorder, width: 1),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: badgeFg,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            consent.purpose,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF334155), // High contrast Slate 700
              height: 1.35,
            ),
          ),
          const Divider(height: 22, color: Color(0xFFF1F5F9)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Version: ${consent.version} • Source: ${consent.source}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B), // Slate 500 - clear & legible
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              consent.isGranted
                  ? OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFBE123C), // Rose 700
                        backgroundColor: const Color(0xFFFFF1F2),
                        side: const BorderSide(color: Color(0xFFFDA4AF), width: 1.2),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Revoke Consent',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                      onPressed: () async {
                        await service.updateConsent(
                          patientId: consent.patientId,
                          consentType: consent.consentType,
                          purpose: consent.purpose,
                          status: ConsentStatus.revoked,
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Consent revoked for ${_formatConsentTitle(consent.consentType)}. Telemetry paused.'),
                              backgroundColor: Colors.red.shade800,
                            ),
                          );
                        }
                        setState(() {});
                      },
                    )
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Grant Consent',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                      onPressed: () async {
                        await service.updateConsent(
                          patientId: consent.patientId,
                          consentType: consent.consentType,
                          purpose: consent.purpose,
                          status: ConsentStatus.granted,
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Consent granted for ${_formatConsentTitle(consent.consentType)}.'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        }
                        setState(() {});
                      },
                    ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatConsentTitle(ConsentType type) {
    switch (type) {
      case ConsentType.rpmMonitoring:
        return 'Remote Monitoring Data Collection';
      case ConsentType.caregiverAccess:
        return 'Family Caregiver Access Rights';
      case ConsentType.telehealthRecording:
        return 'Audio/Video Telehealth Consultation';
      case ConsentType.researchDataSharing:
        return 'De-Identified Research Data Sharing';
    }
  }
}
