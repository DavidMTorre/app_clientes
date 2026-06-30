import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_monitor.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/providers/supabase_provider.dart';
import '../../../auth/data/providers/cliente_auth_repository_provider.dart';
import '../../domain/services/perfil_repository.dart';
import '../datasources/perfil_local_datasource.dart';
import '../datasources/perfil_remote_datasource.dart';
import '../repositories/perfil_repository_impl.dart';

final perfilRepositoryProvider = Provider<PerfilRepository>((ref) {
  return PerfilRepositoryImpl(
    localDatasource: PerfilLocalDatasource(ref.read(localDbProvider)),
    remoteDatasource: PerfilRemoteDatasource(ref.read(supabaseClientProvider)),
    networkMonitor: ref.read(networkMonitorProvider),
    authRepository: ref.read(clienteAuthRepositoryProvider),
  );
});
