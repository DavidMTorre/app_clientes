class NotificationService {
  Future<void> initialize() async {
    await initializeLocalNotifications();
    await initializeFirebaseMessaging();
  }

  Future<void> initializeLocalNotifications() async {}

  Future<void> initializeFirebaseMessaging() async {}

  Future<bool> requestPermissions() async {
    return false;
  }
}
