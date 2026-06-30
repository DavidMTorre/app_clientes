import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_monitor.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/providers/supabase_provider.dart';
import '../../../auth/data/providers/cliente_auth_repository_provider.dart';
import '../../domain/services/credito_repository.dart';
import '../datasources/credito_local_datasource.dart';
import '../datasources/credito_remote_datasource.dart';
import '../repositories/credito_repository_impl.dart';

final creditoRepositoryProvider = Provider<CreditoRepository>((ref) {
  return CreditoRepositoryImpl(
    localDatasource: CreditoLocalDatasource(ref.read(localDbProvider)),
    remoteDatasource: CreditoRemoteDatasource(ref.read(supabaseClientProvider)),
    networkMonitor: ref.read(networkMonitorProvider),
    authRepository: ref.read(clienteAuthRepositoryProvider),
  );
});
