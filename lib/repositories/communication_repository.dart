import '../models/message_model.dart';
import '../models/notification_model.dart';
import '../models/patient_history_event_model.dart';
import '../services/storage_service.dart';

class CommunicationRepository {
  final StorageService _storage;

  CommunicationRepository(this._storage);

  // Messages
  List<MessageModel> getMessagesForPatient(String patientId) {
    final list = _storage.getMessages();
    final patientMessages = list.where((m) => m.patientId == patientId).toList();
    patientMessages.sort((a, b) => a.sentAt.compareTo(b.sentAt));
    return patientMessages;
  }

  Future<void> sendMessage(MessageModel message) async {
    final list = _storage.getMessages();
    list.add(message);
    await _storage.saveMessages(list);
  }

  Future<void> markMessagesAsRead(String patientId) async {
    final list = _storage.getMessages();
    bool updated = false;
    for (int i = 0; i < list.length; i++) {
      if (list[i].patientId == patientId && !list[i].isRead) {
        list[i] = list[i].copyWith(isRead: true);
        updated = true;
      }
    }
    if (updated) {
      await _storage.saveMessages(list);
    }
  }

  // Notifications
  List<NotificationModel> getNotifications() {
    final list = _storage.getNotifications();
    list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return list;
  }

  int getUnreadNotificationCount() {
    final list = _storage.getNotifications();
    return list.where((n) => !n.isRead).length;
  }

  Future<void> addNotification(NotificationModel notification) async {
    final list = _storage.getNotifications();
    list.insert(0, notification);
    await _storage.saveNotifications(list);
  }

  Future<void> markNotificationRead(String id) async {
    final list = _storage.getNotifications();
    final index = list.indexWhere((n) => n.id == id);
    if (index != -1) {
      list[index] = list[index].copyWith(isRead: true);
      await _storage.saveNotifications(list);
    }
  }

  // Patient History Events
  List<PatientHistoryEventModel> getHistoryForPatient(String patientId) {
    final list = _storage.getHistory();
    final patientEvents = list.where((e) => e.patientId == patientId).toList();
    patientEvents.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return patientEvents;
  }

  Future<void> addHistoryEvent(PatientHistoryEventModel event) async {
    final list = _storage.getHistory();
    list.insert(0, event);
    await _storage.saveHistory(list);
  }
}
