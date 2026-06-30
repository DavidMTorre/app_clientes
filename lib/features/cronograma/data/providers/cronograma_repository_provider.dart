import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_monitor.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/providers/supabase_provider.dart';
import '../../../auth/data/providers/cliente_auth_repository_provider.dart';
import '../../domain/services/cronograma_repository.dart';
import '../datasources/cronograma_local_datasource.dart';
import '../datasources/cronograma_remote_datasource.dart';
import '../repositories/cronograma_repository_impl.dart';

final cronogramaRepositoryProvider = Provider<CronogramaRepository>((ref) {
  return CronogramaRepositoryImpl(
    localDatasource: CronogramaLocalDatasource(ref.read(localDbProvider)),
    remoteDatasource: CronogramaRemoteDatasource(ref.read(supabaseClientProvider)),
    networkMonitor: ref.read(networkMonitorProvider),
    authRepository: ref.read(clienteAuthRepositoryProvider),
  );
});
