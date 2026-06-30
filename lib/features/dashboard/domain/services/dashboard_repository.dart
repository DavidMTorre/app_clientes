import '../models/dashboard_result.dart';
import '../models/dashboard_resumen_model.dart';

abstract class DashboardRepository {
  Future<DashboardResumenModel?> obtenerDashboard();

  Future<DashboardResult> sincronizarDashboard();

  Future<DateTime?> obtenerUltimaActualizacion();
}
