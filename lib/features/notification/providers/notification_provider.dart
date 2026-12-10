import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/notification_model.dart';
import '../repositories/notification_repository.dart';
import '../services/notification_service.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository(NotificationService());
});

final notificationListProvider = FutureProvider<List<NotificationModel>>((
  ref,
) async {
  final repo = ref.read(notificationRepositoryProvider);
  return await repo.getNotifications();
});

final notificationUnreadCountProvider = FutureProvider<int>((ref) async {
  final repo = ref.read(notificationRepositoryProvider);
  return await repo.getUnreadCount();
});

final notificationActionProvider = Provider<NotificationActionNotifier>((ref) {
  return NotificationActionNotifier(ref);
});

class NotificationActionNotifier {
  final Ref ref;
  NotificationActionNotifier(this.ref);

  Future<NotificationModel> markAsRead(int id) async {
    final repo = ref.read(notificationRepositoryProvider);
    final result = await repo.markAsRead(id);
    // Refresh list dan count setelah mark as read
    ref.invalidate(notificationListProvider);
    ref.invalidate(notificationUnreadCountProvider);
    return result;
  }
}
