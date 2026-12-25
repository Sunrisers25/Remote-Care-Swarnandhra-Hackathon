import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Branding - Bevel Slate & Medical Precision
  static const Color primary = Color(0xFF0F172A); // Obsidian / Deep Slate (Bevel's primary dark accent)
  static const Color primaryLight = Color(0xFFF1F5F9); // Crisp Slate 100
  static const Color primaryDark = Color(0xFF020617); // Slate 950
  static const Color primaryAccent = Color(0xFF2563EB); // Biometric Electric Blue
  static const Color primarySurface = Color(0xFFF8FAFC); // Clean Canvas 50

  // Secondary Brand Accent - Health Precision Emerald / Teal
  static const Color secondary = Color(0xFF059669); // Emerald 600
  static const Color secondaryLight = Color(0xFFECFDF5); // Emerald 50
  static const Color secondaryDark = Color(0xFF047857); // Emerald 700

  // Semantic Status Colors (Bevel Precision Badges)
  static const Color statusNormal = Color(0xFF10B981); // Emerald 500
  static const Color statusNormalBg = Color(0xFFECFDF5); // Soft Mint Pill
  static const Color statusNormalText = Color(0xFF047857); // High contrast text
  static const Color normalSurface = Color(0xFFECFDF5);
  static const Color normalDark = Color(0xFF047857);
  static const Color success = Color(0xFF10B981);

  static const Color statusAttention = Color(0xFFF59E0B); // Amber 500
  static const Color statusAttentionBg = Color(0xFFFFFBEB); // Soft Amber Pill
  static const Color statusAttentionText = Color(0xFFB45309); // Amber 700
  static const Color attentionSurface = Color(0xFFFFFBEB);
  static const Color attentionDark = Color(0xFFB45309);

  static const Color statusConcerning = Color(0xFFF43F5E); // Rose 500
  static const Color statusConcerningBg = Color(0xFFFFF1F2); // Soft Rose Pill
  static const Color statusConcerningText = Color(0xFFBE123C); // Rose 700
  static const Color criticalSurface = Color(0xFFFFF1F2);
  static const Color criticalDark = Color(0xFFBE123C);
  static const Color criticalAlert = Color(0xFFF43F5E);

  // Background & Surface (Bevel Light Canvas: ultra-soft mist with crisp pure-white cards)
  static const Color background = Color(0xFFF6F8FA); // Bevel Mist Canvas
  static const Color surface = Color(0xFFFFFFFF); // Pure Card White
  static const Color surfaceVariant = Color(0xFFF1F4F9); // Light Gray fill

  // Neutral Color Palette
  static const Color neutral100 = Color(0xFFF1F4F9);
  static const Color neutral200 = Color(0xFFE2E8F0);
  static const Color neutral300 = Color(0xFFCBD5E1);
  static const Color neutral500 = Color(0xFF64748B); // Slate 500
  static const Color neutral700 = Color(0xFF334155); // Slate 700
  static const Color neutral800 = Color(0xFF1E293B); // Slate 800
  static const Color neutral900 = Color(0xFF0F172A);

  // Borders & Dividers - Ultra-subtle hairline outlines
  static const Color border = Color(0xFFEDF2F7); // Subtle card hairline
  static const Color borderDark = Color(0xFFCBD5E1);

  // Typography Colors - High readability & high contrast
  static const Color textPrimary = Color(0xFF0F172A); // Slate 900
  static const Color textSecondary = Color(0xFF475569); // Slate 600 (Darker & much clearer on white cards)
  static const Color textMuted = Color(0xFF64748B); // Slate 500 (Clean, legible captions)

  // Functional & Biometric Gauges
  static const Color cardShadow = Color(0x080F172A); // Soft 4% shadow
  static const Color cardShadowElevated = Color(0x100F172A);
  static const Color overlay = Color(0x66000000);
  static const Color frostedGlass = Color(0xF2FFFFFF);
  static const Color medicalCyan = Color(0xFF0EA5E9); // Sky 500
  static const Color medicalCyanLight = Color(0xFFF0F9FF); // Sky 50
  static const Color pulseGreen = Color(0xFF10B981);
  static const Color pulseGreenGlow = Color(0x3310B981);

  // Biometric Specific Accents (Bevel gauges: Heart, SpO2, Temp, Glucose)
  static const Color gaugeHeart = Color(0xFF3B82F6); // Blue 500
  static const Color gaugeSpO2 = Color(0xFF10B981); // Emerald 500
  static const Color gaugeTemp = Color(0xFF14B8A6); // Teal 500
  static const Color gaugeGlucose = Color(0xFFF59E0B); // Amber 500
  static const Color gaugeSleep = Color(0xFFF97316); // Orange 500

  // Healthcare Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroHealthcareGradient = LinearGradient(
    colors: [Color(0xFF0F172A), Color(0xFF1E3A8A), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardHeaderGradient = LinearGradient(
    colors: [Color(0xFFF8FAFC), Color(0xFFF1F5F9)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient vitalPulseGradient = LinearGradient(
    colors: [Color(0xFF2563EB), Color(0xFF06B6D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
