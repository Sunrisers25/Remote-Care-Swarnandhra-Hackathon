import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/message_model.dart';
import '../models/patient_history_event_model.dart';
import '../models/user_model.dart';
import '../repositories/communication_repository.dart';

class CommunicationProvider extends ChangeNotifier {
  final CommunicationRepository _repository;
  static const _uuid = Uuid();

  CommunicationProvider(this._repository);

  List<MessageModel> getMessagesForPatient(String patientId) {
    return _repository.getMessagesForPatient(patientId);
  }

  Future<void> sendMessage({
    required String patientId,
    required String content,
    required UserModel currentUser,
  }) async {
    final message = MessageModel(
      id: _uuid.v4(),
      patientId: patientId,
      senderId: currentUser.id,
      senderName: currentUser.name,
      senderRole: currentUser.role,
      content: content.trim(),
      sentAt: DateTime.now(),
      isRead: false,
    );

    await _repository.sendMessage(message);
    notifyListeners();
  }

  Future<void> markMessagesAsRead(String patientId) async {
    await _repository.markMessagesAsRead(patientId);
    notifyListeners();
  }

  List<PatientHistoryEventModel> getHistoryForPatient(String patientId) {
    return _repository.getHistoryForPatient(patientId);
  }

  Future<void> logHistoryEvent({
    required String patientId,
    required String title,
    required String description,
    required HistoryEventType type,
    String? actorName,
  }) async {
    final event = PatientHistoryEventModel(
      id: _uuid.v4(),
      patientId: patientId,
      title: title,
      description: description,
      type: type,
      timestamp: DateTime.now(),
      actorName: actorName ?? 'Care Team',
    );

    await _repository.addHistoryEvent(event);
    notifyListeners();
  }
}
