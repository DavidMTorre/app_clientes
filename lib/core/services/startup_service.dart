import '../storage/local_db.dart';
import '../utils/app_logger.dart';
import 'notification_service.dart';

class StartupService {
  StartupService({
    required this.localDb,
    required this.notificationService,
  });

  final LocalDb localDb;
  final NotificationService notificationService;

  Future<void> initialize() async {
    AppLogger.info('Starting application initialization');

    await localDb.init();
    AppLogger.info('LocalDb initialized');

    await notificationService.initialize();
    AppLogger.info('NotificationService initialized');

    AppLogger.info('Application initialization completed');
  }
}
