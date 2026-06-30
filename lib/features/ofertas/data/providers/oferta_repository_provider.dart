import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_monitor.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/providers/supabase_provider.dart';
import '../../../auth/data/providers/cliente_auth_repository_provider.dart';
import '../../domain/services/oferta_repository.dart';
import '../datasources/oferta_local_datasource.dart';
import '../datasources/oferta_remote_datasource.dart';
import '../repositories/oferta_repository_impl.dart';

final ofertaRepositoryProvider = Provider<OfertaRepository>((ref) {
  return OfertaRepositoryImpl(
    localDatasource: OfertaLocalDatasource(ref.read(localDbProvider)),
    remoteDatasource: OfertaRemoteDatasource(ref.read(supabaseClientProvider)),
    networkMonitor: ref.read(networkMonitorProvider),
    authRepository: ref.read(clienteAuthRepositoryProvider),
  );
});
