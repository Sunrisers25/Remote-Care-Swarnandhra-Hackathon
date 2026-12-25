import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/pulse_indicator.dart';
import '../admin/admin_dashboard_screen.dart';
import '../caregiver/caregiver_dashboard_screen.dart';
import '../healthcare/healthcare_main_navigation.dart';
import '../patient/patient_main_navigation.dart';
import '../resilience/engineering_demo_screen.dart';
import 'role_selection_screen.dart';

class DemoLoginScreen extends StatefulWidget {
  final UserRole initialRole;

  const DemoLoginScreen({
    super.key,
    this.initialRole = UserRole.healthcare,
  });

  @override
  State<DemoLoginScreen> createState() => _DemoLoginScreenState();
}

class _DemoLoginScreenState extends State<DemoLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late UserRole _selectedRole;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isBiometricScanning = false;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole;
    _applyDemoCredentials(_selectedRole);
  }

  void _applyDemoCredentials(UserRole role) {
    switch (role) {
      case UserRole.patient:
        _emailController.text = AppStrings.demoPatientEmail;
        break;
      case UserRole.caregiver:
        _emailController.text = 'caregiver.elena@remotecare.io';
        break;
      case UserRole.nurse:
        _emailController.text = 'nurse.clara@remotecare.io';
        break;
      case UserRole.admin:
        _emailController.text = 'admin.marcus@remotecare.io';
        break;
      case UserRole.monitoringStaff:
        _emailController.text = 'ops.developer@remotecare.io';
        break;
      case UserRole.clinician:
      case UserRole.healthcare:
        _emailController.text = AppStrings.demoClinicianEmail;
        break;
    }
    _passwordController.text = AppStrings.demoPassword;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin({bool isBiometric = false}) async {
    if (!isBiometric && !_formKey.currentState!.validate()) return;

    if (isBiometric) {
      setState(() => _isBiometricScanning = true);
      await Future.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      setState(() => _isBiometricScanning = false);
    }

    final auth = context.read<AuthProvider>();
    final success = await auth.login(
      email: _emailController.text,
      password: _passwordController.text,
      requestedRole: _selectedRole,
    );

    if (!mounted) return;

    if (success) {
      if (_selectedRole == UserRole.patient) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const PatientMainNavigation()),
          (route) => false,
        );
      } else if (_selectedRole == UserRole.caregiver) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const CaregiverDashboardScreen()),
          (route) => false,
        );
      } else if (_selectedRole == UserRole.admin) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
          (route) => false,
        );
      } else if (_selectedRole == UserRole.monitoringStaff) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const EngineeringDemoScreen()),
          (route) => false,
        );
      } else {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const HealthcareMainNavigation()),
          (route) => false,
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              auth.errorMessage ?? 'Login failed. Please verify credentials.'),
          backgroundColor: AppColors.statusConcerning,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Color _getRoleThemeColor(UserRole role) {
    switch (role) {
      case UserRole.patient:
        return AppColors.primary;
      case UserRole.caregiver:
        return Colors.purple.shade700;
      case UserRole.nurse:
        return Colors.teal.shade700;
      case UserRole.admin:
        return Colors.indigo.shade700;
      case UserRole.monitoringStaff:
        return Colors.deepOrange;
      case UserRole.clinician:
      case UserRole.healthcare:
        return AppColors.secondary;
    }
  }

  String _getRoleDisplayName(UserRole role) {
    switch (role) {
      case UserRole.patient:
        return 'Alex Rivera';
      case UserRole.caregiver:
        return 'Elena Rivera';
      case UserRole.nurse:
        return 'Nurse Clara Barton, RN';
      case UserRole.admin:
        return 'Marcus Vance, MHA';
      case UserRole.monitoringStaff:
        return 'Alex Developer';
      case UserRole.clinician:
      case UserRole.healthcare:
        return 'Dr. Sarah Chen, MD';
    }
  }

  String _getRoleBadge(UserRole role) {
    switch (role) {
      case UserRole.patient:
        return 'HYPERTENSION PATIENT';
      case UserRole.caregiver:
        return 'DESIGNATED CAREGIVER';
      case UserRole.nurse:
        return 'RPM CARE COORDINATOR';
      case UserRole.admin:
        return 'HEALTH SYSTEM ADMIN';
      case UserRole.monitoringStaff:
        return 'SRE & DEVOPS ENGINEER';
      case UserRole.clinician:
      case UserRole.healthcare:
        return 'LEAD CARDIOLOGIST';
    }
  }

  String _getRoleFacility(UserRole role) {
    switch (role) {
      case UserRole.patient:
        return 'Enrolled in Hypertension Remote Monitoring Plan';
      case UserRole.caregiver:
        return 'Primary Care Coordinator for Alex Rivera';
      case UserRole.nurse:
        return 'Metro General Hospital • Tele-Triage Desk';
      case UserRole.admin:
        return 'Metro Health System • Operations Governance';
      case UserRole.monitoringStaff:
        return 'RemoteCare Distributed Cloud Infrastructure';
      case UserRole.clinician:
      case UserRole.healthcare:
        return 'Metro General Hospital • Cardiology Department';
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final themeColor = _getRoleThemeColor(_selectedRole);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        color: AppColors.background,
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
              // 1. Top Clinical Healthcare Banner
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                decoration: const BoxDecoration(
                  gradient: AppColors.heroHealthcareGradient,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Real-Time Pulse Chip & Security badge
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.16),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.25)),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              RealtimePulseDot(
                                size: 7,
                                color: Color(0xFF34D399), // Emerald 400
                              ),
                              SizedBox(width: 6),
                              Text(
                                'REAL-TIME TELEMETRY GATEWAY',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.lock_rounded,
                                  color: Colors.white, size: 13),
                              SizedBox(width: 5),
                              Text(
                                'TLS 1.3',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // App Title & Brand
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.asset(
                              'assets/icons/app_logo.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'RemoteCare',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                            Text(
                              'Clinical RPM & Chronic Care Platform',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 2. Main Login Card Body
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Persona Switcher Bar Title
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'SELECT CARE PERSONA',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color: Color(0xFF334155),
                          ),
                        ),
                        Text(
                          '1-Tap Demo Switch',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F766E),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // 6-Role Persona Switcher Chips Row
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildPersonaChip(
                            role: UserRole.healthcare,
                            label: 'Clinician (Dr. Chen)',
                            icon: Icons.local_hospital_rounded,
                            color: AppColors.secondary,
                          ),
                          const SizedBox(width: 8),
                          _buildPersonaChip(
                            role: UserRole.nurse,
                            label: 'Nurse (Clara)',
                            icon: Icons.badge_rounded,
                            color: Colors.teal.shade700,
                          ),
                          const SizedBox(width: 8),
                          _buildPersonaChip(
                            role: UserRole.patient,
                            label: 'Patient (Alex)',
                            icon: Icons.person_rounded,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          _buildPersonaChip(
                            role: UserRole.caregiver,
                            label: 'Caregiver (Elena)',
                            icon: Icons.family_restroom_rounded,
                            color: Colors.purple.shade700,
                          ),
                          const SizedBox(width: 8),
                          _buildPersonaChip(
                            role: UserRole.admin,
                            label: 'Admin (Marcus)',
                            icon: Icons.admin_panel_settings_rounded,
                            color: Colors.indigo.shade700,
                          ),
                          const SizedBox(width: 8),
                          _buildPersonaChip(
                            role: UserRole.monitoringStaff,
                            label: 'DevOps / SRE',
                            icon: Icons.bug_report_rounded,
                            color: Colors.deepOrange,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Active Persona Profile Card
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: themeColor.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: themeColor.withOpacity(0.24), width: 1.5),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: themeColor.withOpacity(0.15),
                            child: Icon(
                              _getRoleIcon(_selectedRole),
                              color: themeColor,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        _getRoleDisplayName(_selectedRole),
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: themeColor,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        _getRoleBadge(_selectedRole),
                                        style: const TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _getRoleFacility(_selectedRole),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Login Form Card
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                        boxShadow: const [
                          BoxShadow(
                            color: AppColors.cardShadow,
                            blurRadius: 10,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Sign In to Your Account',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Demo credentials automatically populated for ${_getRoleDisplayName(_selectedRole)}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Email Field
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                labelText: 'Professional Email / ID',
                                prefixIcon: Icon(Icons.badge_outlined,
                                    color: themeColor, size: 20),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Email is required';
                                }
                                if (!v.contains('@')) {
                                  return 'Enter a valid email';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),

                            // Password Field
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: Icon(Icons.lock_outline_rounded,
                                    color: themeColor, size: 20),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    size: 20,
                                    color: AppColors.textSecondary,
                                  ),
                                  onPressed: () => setState(() =>
                                      _obscurePassword = !_obscurePassword),
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Password is required';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 18),

                            // Primary Sign In Button
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: themeColor,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 1,
                                ),
                                onPressed: auth.isLoading
                                    ? null
                                    : () => _handleLogin(),
                                child: auth.isLoading
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  Colors.white),
                                        ),
                                      )
                                    : Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Icon(Icons.login_rounded,
                                              size: 19),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Sign In as ${_selectedRole == UserRole.clinician || _selectedRole == UserRole.healthcare ? "Dr. Chen" : _getRoleDisplayName(_selectedRole)}',
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                            const SizedBox(height: 10),

                            // 1-Tap Biometric Instant Sign In
                            SizedBox(
                              width: double.infinity,
                              height: 44,
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: themeColor,
                                  side: BorderSide(
                                      color: themeColor.withOpacity(0.35),
                                      width: 1),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: _isBiometricScanning
                                    ? null
                                    : () => _handleLogin(isBiometric: true),
                                icon: _isBiometricScanning
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2),
                                      )
                                    : const Icon(Icons.fingerprint_rounded,
                                        size: 20),
                                label: Text(
                                  _isBiometricScanning
                                      ? 'Scanning Biometrics...'
                                      : 'Quick 1-Tap Biometric Sign In',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Security & Compliance Seal Badges
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _SecurityBadge(
                            icon: Icons.shield_outlined,
                            label: 'HIPAA / GDPR',
                          ),
                          _SecurityBadge(
                            icon: Icons.verified_user_outlined,
                            label: 'FDA CDS Safe',
                          ),
                          _SecurityBadge(
                            icon: Icons.cloud_done_outlined,
                            label: 'HL7 FHIR R4',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Architecture Directory Link
                    Center(
                      child: TextButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const RoleSelectionScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.hub_outlined, size: 16),
                        label: const Text(
                          'View Role Architecture Directory',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),

                    // CDS Safety Disclaimer
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          AppStrings.clinicalSafetyNotice,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildPersonaChip({
    required UserRole role,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    final isSelected = _selectedRole == role;

    return ChoiceChip(
      avatar: Icon(icon, size: 16, color: isSelected ? Colors.white : color),
      label: Text(label),
      selected: isSelected,
      selectedColor: color,
      backgroundColor: color.withOpacity(0.08),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
        color: isSelected ? Colors.white : color,
      ),
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _selectedRole = role;
            _applyDemoCredentials(role);
          });
        }
      },
    );
  }

  IconData _getRoleIcon(UserRole role) {
    switch (role) {
      case UserRole.patient:
        return Icons.person_rounded;
      case UserRole.caregiver:
        return Icons.family_restroom_rounded;
      case UserRole.nurse:
        return Icons.badge_rounded;
      case UserRole.admin:
        return Icons.admin_panel_settings_rounded;
      case UserRole.monitoringStaff:
        return Icons.bug_report_rounded;
      case UserRole.clinician:
      case UserRole.healthcare:
        return Icons.local_hospital_rounded;
    }
  }
}

class _SecurityBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SecurityBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.primary),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
