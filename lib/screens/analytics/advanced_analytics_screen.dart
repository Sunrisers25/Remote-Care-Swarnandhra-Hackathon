import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class AdvancedAnalyticsScreen extends StatefulWidget {
  const AdvancedAnalyticsScreen({super.key});

  @override
  State<AdvancedAnalyticsScreen> createState() => _AdvancedAnalyticsScreenState();
}

class _AdvancedAnalyticsScreenState extends State<AdvancedAnalyticsScreen> {
  String _selectedOrg = 'Metro Health System';
  String _selectedProgram = 'All Chronic Programs';
  String _selectedHorizon = 'Last 30 Days';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Executive & Clinical Analytics',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
            // Filter Bar
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: _selectedOrg,
                          decoration: const InputDecoration(
                            labelText: 'Organization',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'Metro Health System', child: Text('Metro Health', style: TextStyle(fontSize: 12))),
                            DropdownMenuItem(value: 'Valley Care Network', child: Text('Valley Care', style: TextStyle(fontSize: 12))),
                          ],
                          onChanged: (val) => setState(() => _selectedOrg = val!),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          isExpanded: true,
                          initialValue: _selectedProgram,
                          decoration: const InputDecoration(
                            labelText: 'Program',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'All Chronic Programs', child: Text('All Programs', style: TextStyle(fontSize: 12))),
                            DropdownMenuItem(value: 'Hypertension RPM', child: Text('Hypertension', style: TextStyle(fontSize: 12))),
                            DropdownMenuItem(value: 'Heart Failure Care', child: Text('Heart Failure', style: TextStyle(fontSize: 12))),
                          ],
                          onChanged: (val) => setState(() => _selectedProgram = val!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['7 Days', 'Last 30 Days', '90 Days', 'Year to Date'].map((h) {
                        final isSelected = _selectedHorizon == h;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(h, style: TextStyle(fontSize: 11, color: isSelected ? Colors.white : AppColors.textPrimary)),
                            selected: isSelected,
                            selectedColor: AppColors.primary,
                            onSelected: (s) => setState(() => _selectedHorizon = h),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Top-Line KPI Cards
            Row(
              children: [
                Expanded(child: _buildKpiCard('Monitored Patients', '13', '+3 this month', const Color(0xFF2563EB), Icons.people_outline_rounded)),
                const SizedBox(width: 12),
                Expanded(child: _buildKpiCard('Protocol Adherence', '89.4%', 'Above 80% target', const Color(0xFF16A34A), Icons.task_alt_rounded)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildKpiCard('Avg Resolution Time', '14.2 min', '-2.4 min vs last mo', const Color(0xFF0D9488), Icons.timer_outlined)),
                const SizedBox(width: 12),
                Expanded(child: _buildKpiCard('Active Alerts', '3', '2 requires review', const Color(0xFFEA580C), Icons.notifications_active_outlined)),
              ],
            ),
            const SizedBox(height: 20),

            // Chronic Care Program Benchmarks
            const Text(
              'Program Performance & Adherence Rates',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _buildProgramRow('Hypertension Remote Care', 92, '9/10 Patients Active', Colors.blue),
            const SizedBox(height: 8),
            _buildProgramRow('Heart Failure Hemodynamics', 85, '2/2 Patients Active', Colors.teal),
            const SizedBox(height: 8),
            _buildProgramRow('Type 2 Diabetes Glycemic Care', 90, '2/2 Patients Active', Colors.purple),
            const SizedBox(height: 20),

            // Clinical Action Velocity
            const Text(
              'Clinical Action Velocity & Tasks',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: const Column(
                children: [
                  _VelocityItem(label: 'Observations Ingested (30d)', value: '384 readings'),
                  Divider(height: 16),
                  _VelocityItem(label: 'Triage Signals Generated', value: '18 signals'),
                  Divider(height: 16),
                  _VelocityItem(label: 'Follow-Up Tasks Completed', value: '15 / 17 (88%)'),
                  Divider(height: 16),
                  _VelocityItem(label: 'Caregiver Engagement Index', value: '94% active'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiCard(String title, String value, String sub, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: color),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF64748B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: color,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            sub,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF475569),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgramRow(String name, int percentage, String patients, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$percentage%',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: percentage / 100.0,
              backgroundColor: color.withOpacity(0.12),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            patients,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}

class _VelocityItem extends StatelessWidget {
  final String label;
  final String value;

  const _VelocityItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF475569),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}
