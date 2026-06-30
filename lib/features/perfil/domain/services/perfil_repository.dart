import '../models/perfil_result.dart';
import '../models/perfil_resumen_model.dart';

abstract class PerfilRepository {
  Future<PerfilResumenModel> obtenerPerfil();

  Future<PerfilResult> sincronizarPerfil();

  Future<DateTime?> obtenerUltimaActualizacion();

  Future<void> eliminarCache(String clienteId);
}
