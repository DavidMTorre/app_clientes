import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/santander_clientes_app.dart';
import 'core/config/app_config.dart';
import 'core/config/core_api_config.dart';
import 'core/config/environment.dart';
import 'core/providers/app_providers.dart';
import 'core/services/notification_service.dart';
import 'core/services/startup_service.dart';
import 'core/storage/local_db.dart';
import 'core/utils/app_logger.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AppConfig.initialize(
    kReleaseMode ? Environment.production : Environment.development,
  );

  CoreApiConfig.initialize(
    kReleaseMode ? Environment.production : Environment.development,
  );
  // Core en Render: https://core-santander.onrender.com (prod y debug)
  // Core local (descomentar para desarrollo contra FastAPI en la máquina):
  // CoreApiConfig.configure(baseUrl: CoreApiConfig.localDevelopmentBaseUrl);

  final config = AppConfig.instance;

  AppLogger.info('Initializing Supabase (${config.environmentName})');

  await Supabase.initialize(
    url: 'https://ojzlzzlgyevbtpvlnauf.supabase.co',          // https://xxxx.supabase.co
    publishableKey: 'sb_publishable_qwhln0XhgouAfAjBH9P7AA_m0VbUo_j',
    realtimeClientOptions: const RealtimeClientOptions(
      logLevel: RealtimeLogLevel.info,
    ),
  );

  final localDb = LocalDb();
  final notificationService = NotificationService();

  final startupService = StartupService(
    localDb: localDb,
    notificationService: notificationService,
  );

  await startupService.initialize();

  runApp(
    ProviderScope(
      overrides: [
        localDbProvider.overrideWithValue(localDb),
        notificationServiceProvider.overrideWithValue(notificationService),
      ],
      child: const SantanderClientesApp(),
    ),
  );
}
