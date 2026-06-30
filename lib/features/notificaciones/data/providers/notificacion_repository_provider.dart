import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_monitor.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/providers/supabase_provider.dart';
import '../../../auth/data/providers/cliente_auth_repository_provider.dart';
import '../../domain/services/notificacion_repository.dart';
import '../datasources/notificacion_local_datasource.dart';
import '../datasources/notificacion_remote_datasource.dart';
import '../repositories/notificacion_repository_impl.dart';

final notificacionRepositoryProvider = Provider<NotificacionRepository>((ref) {
  return NotificacionRepositoryImpl(
    localDatasource: NotificacionLocalDatasource(ref.read(localDbProvider)),
    remoteDatasource:
        NotificacionRemoteDatasource(ref.read(supabaseClientProvider)),
    networkMonitor: ref.read(networkMonitorProvider),
    authRepository: ref.read(clienteAuthRepositoryProvider),
  );
});
