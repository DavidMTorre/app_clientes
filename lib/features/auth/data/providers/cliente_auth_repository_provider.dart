import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_monitor.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/providers/core_api_provider.dart';
import '../../domain/services/cliente_auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';
import '../repositories/cliente_auth_repository_impl.dart';

final clienteAuthRepositoryProvider = Provider<ClienteAuthRepository>((ref) {
  return ClienteAuthRepositoryImpl(
    localDatasource: AuthLocalDatasource(ref.read(localDbProvider)),
    remoteDatasource: AuthRemoteDatasource(ref.read(coreHttpClientProvider)),
    networkMonitor: ref.read(networkMonitorProvider),
  );
});
