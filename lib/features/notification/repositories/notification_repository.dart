import '../models/notification_model.dart';
import '../services/notification_service.dart';

class NotificationRepository {
  final NotificationService service;
  NotificationRepository(this.service);

  Future<List<NotificationModel>> getNotifications() =>
      service.getNotifications();

  Future<NotificationModel> markAsRead(int id) => service.markAsRead(id);

  Future<int> getUnreadCount() => service.getUnreadCount();
}
