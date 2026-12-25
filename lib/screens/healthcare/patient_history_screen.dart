import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../models/patient_history_event_model.dart';
import '../../models/patient_model.dart';
import '../../providers/communication_provider.dart';

class PatientHistoryScreen extends StatefulWidget {
  final PatientModel patient;

  const PatientHistoryScreen({super.key, required this.patient});

  @override
  State<PatientHistoryScreen> createState() => _PatientHistoryScreenState();
}

class _PatientHistoryScreenState extends State<PatientHistoryScreen> {
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final commProvider = Provider.of<CommunicationProvider>(context);
    final allEvents = commProvider.getHistoryForPatient(widget.patient.id);

    // Filter events
    final filteredEvents = allEvents.where((e) {
      if (_selectedFilter == 'All') return true;
      if (_selectedFilter == 'Signals') {
        return e.eventType == HistoryEventType.monitoringSignal ||
            e.eventType == HistoryEventType.signalTriggered;
      }
      if (_selectedFilter == 'Care Plan') {
        return e.eventType == HistoryEventType.planCreated ||
            e.eventType == HistoryEventType.planModified;
      }
      if (_selectedFilter == 'Tasks') {
        return e.eventType == HistoryEventType.followUpCreated ||
            e.eventType == HistoryEventType.followUpCompleted ||
            e.eventType == HistoryEventType.taskCompleted;
      }
      if (_selectedFilter == 'Devices') {
        return e.eventType == HistoryEventType.devicePaired ||
            e.eventType == HistoryEventType.deviceSync;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.patient.name} - Clinical Timeline'),
        actions: [
          IconButton(
            icon: const Icon(Icons.note_add_rounded),
            tooltip: 'Log Clinical Note',
            onPressed: () => _showAddNoteDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                'All',
                'Signals',
                'Tasks',
                'Care Plan',
                'Devices',
              ].map((filter) {
                final isSelected = _selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(filter),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() => _selectedFilter = filter);
                    },
                    selectedColor: AppColors.primarySurface,
                    checkmarkColor: AppColors.primary,
                    labelStyle: TextStyle(
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? AppColors.primary : AppColors.neutral700,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const Divider(height: 1),

          // Events Timeline
          Expanded(
            child: filteredEvents.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.history_rounded,
                            size: 48, color: AppColors.neutral500),
                        const SizedBox(height: 12),
                        const Text(
                          'No timeline events found',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredEvents.length,
                    itemBuilder: (context, index) {
                      final event = filteredEvents[index];
                      final isLast = index == filteredEvents.length - 1;

                      return IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Timeline Axis & Dot (Sharper, more visible to naked eye)
                            Column(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: _getEventColor(event.eventType), // Solid vivid background
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: _getEventColor(event.eventType).withOpacity(0.35),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    _getEventIcon(event.eventType),
                                    size: 19,
                                    color: Colors.white, // Crisp white icon
                                  ),
                                ),
                                if (!isLast)
                                  Expanded(
                                    child: Container(
                                      width: 2.5,
                                      color: const Color(0xFFCBD5E1), // Clearer Slate line
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(width: 14),

                            // Content Card (Clean white with clear border and dark high-contrast text)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x060F172A),
                                        blurRadius: 8,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              event.title,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                                fontSize: 15,
                                                color: Color(0xFF0F172A), // Slate 900
                                                letterSpacing: -0.2,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF1F5F9),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              _formatEventTime(event.timestamp),
                                              style: const TextStyle(
                                                color: Color(0xFF475569), // Slate 600
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        event.description,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF334155), // High contrast slate
                                          height: 1.35,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.verified_rounded,
                                            size: 15,
                                            color: Color(0xFF2563EB), // Medical Blue
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            'Logged by: ${event.actorName}',
                                            style: const TextStyle(
                                              color: Color(0xFF475569), // Slate 600
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Color _getEventColor(HistoryEventType type) {
    switch (type) {
      case HistoryEventType.enrollment:
        return const Color(0xFF0F172A); // Obsidian Slate
      case HistoryEventType.planCreated:
      case HistoryEventType.planModified:
        return const Color(0xFF4F46E5); // Vivid Indigo
      case HistoryEventType.devicePaired:
      case HistoryEventType.deviceSync:
        return const Color(0xFF0D9488); // Medical Teal
      case HistoryEventType.monitoringSignal:
      case HistoryEventType.signalTriggered:
        return const Color(0xFFE11D48); // Rose / Coral Alert
      case HistoryEventType.clinicianReview:
        return const Color(0xFFD97706); // Warm Amber
      case HistoryEventType.followUpCreated:
      case HistoryEventType.followUpCompleted:
      case HistoryEventType.taskCompleted:
        return const Color(0xFF059669); // Vivid Emerald Green
      case HistoryEventType.caregiverAssigned:
      case HistoryEventType.caregiverAction:
        return const Color(0xFF7C3AED); // Vivid Purple
      case HistoryEventType.communication:
        return const Color(0xFF2563EB); // Royal Blue
      case HistoryEventType.healthReading:
        return const Color(0xFF0284C7); // Sky Blue
    }
  }

  IconData _getEventIcon(HistoryEventType type) {
    switch (type) {
      case HistoryEventType.enrollment:
        return Icons.person_add_rounded;
      case HistoryEventType.planCreated:
      case HistoryEventType.planModified:
        return Icons.edit_note_rounded;
      case HistoryEventType.devicePaired:
        return Icons.bluetooth_connected_rounded;
      case HistoryEventType.deviceSync:
        return Icons.sync_rounded;
      case HistoryEventType.monitoringSignal:
      case HistoryEventType.signalTriggered:
        return Icons.warning_rounded;
      case HistoryEventType.clinicianReview:
        return Icons.rate_review_rounded;
      case HistoryEventType.followUpCreated:
      case HistoryEventType.followUpCompleted:
      case HistoryEventType.taskCompleted:
        return Icons.check_circle_rounded;
      case HistoryEventType.caregiverAssigned:
      case HistoryEventType.caregiverAction:
        return Icons.family_restroom_rounded;
      case HistoryEventType.communication:
        return Icons.chat_bubble_rounded;
      case HistoryEventType.healthReading:
        return Icons.favorite_rounded;
    }
  }

  String _formatEventTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${dt.month}/${dt.day} ${dt.hour.toString().padLeft(2, "0")}:${dt.minute.toString().padLeft(2, "0")}';
  }

  void _showAddNoteDialog(BuildContext context) {
    final titleCtrl = TextEditingController(text: 'Clinical Outreach Logged');
    final noteCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Timeline Audit Entry'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Event Title'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Clinical Note / Observation',
                hintText: 'Document action taken, phone consult, etc.',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (noteCtrl.text.trim().isEmpty) return;
              final comm =
                  Provider.of<CommunicationProvider>(context, listen: false);
              await comm.logHistoryEvent(
                patientId: widget.patient.id,
                title: titleCtrl.text.trim(),
                description: noteCtrl.text.trim(),
                type: HistoryEventType.clinicianReview,
                actorName: widget.patient.assignedClinician,
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Log Entry'),
          ),
        ],
      ),
    ).then((_) {
      titleCtrl.dispose();
      noteCtrl.dispose();
    });
  }
}
