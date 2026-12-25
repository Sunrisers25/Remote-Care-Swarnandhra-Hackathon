import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/message_model.dart';
import '../../models/patient_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/communication_provider.dart';
import '../../services/sms_service.dart';

class MessagesScreen extends StatefulWidget {
  final PatientModel patient;

  const MessagesScreen({super.key, required this.patient});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();

  final List<String> _quickChips = [
    'Vitals logged successfully',
    'Morning medication taken on time',
    'Replaced batteries on BP monitor',
    'Experiencing mild morning headache',
    'Question regarding fluid intake targets',
  ];

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage([String? presetText]) async {
    final text = (presetText ?? _textController.text).trim();
    if (text.isEmpty) return;

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final comm = Provider.of<CommunicationProvider>(context, listen: false);
    final user = auth.currentUser ??
        UserModel(
          id: 'user_current',
          name: 'Care Participant',
          email: 'user@remotecare.io',
          role: UserRole.patient,
        );

    await comm.sendMessage(
      patientId: widget.patient.id,
      content: text,
      currentUser: user,
    );

    _textController.clear();
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final comm = Provider.of<CommunicationProvider>(context);
    final messages = comm.getMessagesForPatient(widget.patient.id);
    final currentUserId = auth.currentUser?.id;

    _scrollToBottom();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${widget.patient.name} - Care Team Chat'),
            Text(
              'Dr. Sarah Chen, MD & Nurse Clara Barton, RN',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.sms_rounded),
            tooltip: 'Send Real SMS to ${widget.patient.name}',
            onPressed: () {
              final defaultMsg =
                  'Hello ${widget.patient.name}, this is your RemoteCare clinical team reaching out regarding your care plan. Please review your messages in the app or contact us.';
              SmsService.promptAndSendSms(
                context: context,
                defaultPhone: widget.patient.phone,
                patientName: widget.patient.name,
                defaultMessage: defaultMsg,
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Secure Messaging Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFFF0FDF4),
              border: Border(
                bottom: BorderSide(color: Color(0xFFBBF7D0), width: 1.2),
              ),
            ),
            child: const Row(
              children: [
                Icon(Icons.shield_outlined, size: 16, color: Color(0xFF16A34A)),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'HIPAA-Compliant Encrypted Clinical Channel • TLS 1.3',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF15803D),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Message Bubbles List
          Expanded(
            child: messages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFFCBD5E1)),
                          ),
                          child: const Icon(Icons.forum_outlined,
                              size: 40, color: Color(0xFF64748B)),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'No messages yet',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Send a message to your clinical care team.',
                          style: TextStyle(
                            color: Color(0xFF475569),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final msg = messages[index];
                      final isMe = msg.senderId == currentUserId;

                      return _buildMessageBubble(msg, isMe);
                    },
                  ),
          ),

          // Quick Suggestion Chips
          SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _quickChips.length,
              itemBuilder: (context, i) {
                final chip = _quickChips[i];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    label: Text(chip,
                        style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF334155))),
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 0.5,
                    shadowColor: Colors.black.withOpacity(0.04),
                    onPressed: () => _sendMessage(chip),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // Input Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              border: const Border(
                top: BorderSide(color: Color(0xFFE2E8F0), width: 1.2),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  offset: const Offset(0, -2),
                  blurRadius: 8,
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      textCapitalization: TextCapitalization.sentences,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF0F172A),
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Type a message to care team...',
                        hintStyle: const TextStyle(
                            fontSize: 13.5, color: Color(0xFF94A3B8)),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide:
                              const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide:
                              const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide:
                              const BorderSide(color: Color(0xFF0284C7), width: 1.6),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFF0284C7),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded,
                          color: Colors.white, size: 20),
                      onPressed: () => _sendMessage(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(MessageModel msg, bool isMe) {
    Color bubbleColor;
    Color textColor;
    CrossAxisAlignment align;

    if (isMe) {
      bubbleColor = const Color(0xFF0284C7);
      textColor = Colors.white;
      align = CrossAxisAlignment.end;
    } else {
      bubbleColor = Colors.white;
      textColor = const Color(0xFF0F172A);
      align = CrossAxisAlignment.start;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: align,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                msg.senderName,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF475569),
                ),
              ),
              const SizedBox(width: 6),
              _buildRolePill(msg.senderRole),
            ],
          ),
          const SizedBox(height: 5),
          Container(
            constraints: const BoxConstraints(maxWidth: 290),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: BorderRadius.circular(16).copyWith(
                bottomRight: isMe ? const Radius.circular(3) : const Radius.circular(16),
                bottomLeft: !isMe ? const Radius.circular(3) : const Radius.circular(16),
              ),
              border: Border.all(
                color: isMe ? const Color(0xFF0284C7) : const Color(0xFFCBD5E1),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              msg.content,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: isMe ? FontWeight.w500 : FontWeight.w600,
                color: textColor,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            _formatMessageTime(msg.sentAt),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Color(0xFF94A3B8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRolePill(UserRole role) {
    Color bg;
    Color fg;
    String label;

    switch (role) {
      case UserRole.clinician:
      case UserRole.healthcare:
        bg = const Color(0xFFE0F2FE);
        fg = const Color(0xFF0369A1);
        label = 'MD';
        break;
      case UserRole.nurse:
        bg = const Color(0xFFCCFBF1);
        fg = const Color(0xFF0F766E);
        label = 'RN';
        break;
      case UserRole.caregiver:
        bg = const Color(0xFFF3E8FF);
        fg = const Color(0xFF7E22CE);
        label = 'Caregiver';
        break;
      case UserRole.patient:
        bg = const Color(0xFFF1F5F9);
        fg = const Color(0xFF334155);
        label = 'Patient';
        break;
      case UserRole.admin:
      case UserRole.monitoringStaff:
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFFB45309);
        label = 'Staff';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: fg),
      ),
    );
  }

  String _formatMessageTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, "0")}:${dt.minute.toString().padLeft(2, "0")}';
  }
}
