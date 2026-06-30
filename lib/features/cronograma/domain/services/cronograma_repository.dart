import '../models/cronograma_resumen_model.dart';
import '../models/cronograma_result.dart';
import '../models/pago_model.dart';

abstract class CronogramaRepository {
  Future<CronogramaResumenModel> obtenerCronograma();

  Future<List<PagoModel>> obtenerPagos();

  Future<CronogramaResult> sincronizarCronograma();

  Future<DateTime?> obtenerUltimaActualizacion();
}
