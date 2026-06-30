import '../models/credito_detalle_model.dart';
import '../models/credito_model.dart';
import '../models/credito_result.dart';

abstract class CreditoRepository {
  Future<List<CreditoModel>> obtenerCreditos();

  Future<CreditoDetalleModel?> obtenerDetalleCredito(String creditoId);

  Future<CreditoResult> sincronizarCreditos();

  Future<DateTime?> obtenerUltimaActualizacion();
}
