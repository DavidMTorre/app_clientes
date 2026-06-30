import '../models/oferta_result.dart';
import '../models/ofertas_resumen_model.dart';

abstract class OfertaRepository {
  Future<OfertasResumenModel> obtenerOfertas();

  Future<OfertaResult> sincronizarOfertas();

  Future<DateTime?> obtenerUltimaActualizacion();
}
