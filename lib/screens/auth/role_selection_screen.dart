import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/user_model.dart';
import 'demo_login_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        color: AppColors.background,
        child: SafeArea(
          child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              // App Brand Header
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/icons/app_logo.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.appName,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'RPM & Chronic Care Platform',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Welcome to RemoteCare',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Select your care role to enter the interactive platform demonstration.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),

              // 1. Patient Portal Card
              _RoleCard(
                title: 'Patient Portal',
                subtitle:
                    'Submit vitals, track 30-day health trends, and view personalized care plan goals.',
                badgeText: 'ALEX RIVERA (PATIENT)',
                icon: Icons.person_rounded,
                accentColor: AppColors.primary,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const DemoLoginScreen(
                        initialRole: UserRole.patient,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),

              // 2. Caregiver Portal Card
              _RoleCard(
                title: 'Family Caregiver Portal',
                subtitle:
                    'Monitor loved one\'s vitals, track daily medication checklist, and message the care team.',
                badgeText: 'ELENA RIVERA (CAREGIVER)',
                icon: Icons.family_restroom_rounded,
                accentColor: Colors.purple.shade700,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const DemoLoginScreen(
                        initialRole: UserRole.caregiver,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),

              // 3. Healthcare Team Card
              _RoleCard(
                title: 'Clinical Operations Team',
                subtitle:
                    'Triage concerning signals, customize monitoring plans, view missing readings queue, and coordinate follow-ups.',
                badgeText: 'CLINICIANS & NURSING STAFF',
                icon: Icons.local_hospital_rounded,
                accentColor: AppColors.secondary,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const DemoLoginScreen(
                        initialRole: UserRole.healthcare,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),

              // 4. System Administrator Card
              _RoleCard(
                title: 'System Admin & Governance',
                subtitle:
                    'Manage organizations, view real-time system health, AI ops metrics, and security audit trails.',
                badgeText: 'MARCUS VANCE (ADMIN)',
                icon: Icons.admin_panel_settings_rounded,
                accentColor: Colors.teal.shade700,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const DemoLoginScreen(
                        initialRole: UserRole.admin,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 14),

              // 5. Engineering Demo Console Card
              _RoleCard(
                title: 'Resilience & Failure Simulator',
                subtitle:
                    'Interactive developer console to simulate circuit breakers, idempotency, and dead-letter queues.',
                badgeText: 'ENGINEERING & DEVOPS',
                icon: Icons.bug_report_rounded,
                accentColor: Colors.deepOrange,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const DemoLoginScreen(
                        initialRole: UserRole.monitoringStaff,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 28),

              // Safety note
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.shield_outlined,
                        size: 16, color: AppColors.textSecondary),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AppStrings.clinicalSafetyNotice,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String badgeText;
  final IconData icon;
  final Color accentColor;
  final VoidCallback onTap;

  const _RoleCard({
    required this.title,
    required this.subtitle,
    required this.badgeText,
    required this.icon,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 1.2),
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accentColor, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      badgeText,
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: accentColor,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
