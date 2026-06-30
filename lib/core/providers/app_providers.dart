import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/network_monitor.dart';
import '../services/notification_service.dart';
import '../storage/local_db.dart';

final localDbProvider = Provider<LocalDb>((ref) {
  final localDb = LocalDb();
  ref.onDispose(localDb.close);
  return localDb;
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

final connectivityStreamProvider = StreamProvider<bool>((ref) {
  return ref.watch(networkMonitorProvider).onConnectivityChanged;
});
