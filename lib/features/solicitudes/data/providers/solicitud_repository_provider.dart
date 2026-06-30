import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_monitor.dart';
import '../../../../core/providers/core_api_provider.dart';
import '../../../auth/data/providers/cliente_auth_repository_provider.dart';
import '../../domain/services/solicitud_repository.dart';
import '../datasources/solicitud_remote_datasource.dart';
import '../repositories/solicitud_repository_impl.dart';

final solicitudRepositoryProvider = Provider<SolicitudRepository>((ref) {
  return SolicitudRepositoryImpl(
    remoteDatasource: SolicitudRemoteDatasource(ref.read(coreHttpClientProvider)),
    authRepository: ref.read(clienteAuthRepositoryProvider),
    networkMonitor: ref.read(networkMonitorProvider),
  );
});
