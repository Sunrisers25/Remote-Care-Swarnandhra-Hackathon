import 'package:flutter/foundation.dart';
import '../models/notification_model.dart';
import '../repositories/communication_repository.dart';

class NotificationProvider extends ChangeNotifier {
  final CommunicationRepository _repository;

  List<NotificationModel> _notifications = [];

  NotificationProvider(this._repository) {
    loadNotifications();
  }

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  void loadNotifications() {
    _notifications = _repository.getNotifications();
    notifyListeners();
  }

  Future<void> markAsRead(String id) async {
    await _repository.markNotificationRead(id);
    loadNotifications();
  }

  Future<void> sendNotification(NotificationModel notification) async {
    await _repository.addNotification(notification);
    loadNotifications();
  }
}
