import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../features/reminders/data/notification_service.dart';

part 'notification_providers.g.dart';

@Riverpod(keepAlive: true)
NotificationService notificationService(NotificationServiceRef ref) =>
    NotificationService();
