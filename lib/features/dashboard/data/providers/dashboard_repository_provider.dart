import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/network_monitor.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/providers/supabase_provider.dart';
import '../../../auth/data/providers/cliente_auth_repository_provider.dart';
import '../../domain/services/dashboard_repository.dart';
import '../datasources/dashboard_local_datasource.dart';
import '../datasources/dashboard_remote_datasource.dart';
import '../repositories/dashboard_repository_impl.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepositoryImpl(
    localDatasource: DashboardLocalDatasource(ref.read(localDbProvider)),
    remoteDatasource: DashboardRemoteDatasource(ref.read(supabaseClientProvider)),
    networkMonitor: ref.read(networkMonitorProvider),
    authRepository: ref.read(clienteAuthRepositoryProvider),
  );
});
