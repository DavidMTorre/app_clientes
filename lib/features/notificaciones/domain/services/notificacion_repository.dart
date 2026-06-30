import '../models/dispositivo_cliente_model.dart';
import '../models/notificacion_model.dart';
import '../models/notificacion_result.dart';

abstract class NotificacionRepository {
  Future<List<NotificacionModel>> obtenerNotificaciones();

  Future<NotificacionResult> sincronizarNotificaciones();

  Future<void> marcarComoLeida(String notificacionId);

  Future<void> marcarTodasComoLeidas();

  Future<DateTime?> obtenerUltimaActualizacion();

  Future<void> registrarDispositivo(DispositivoClienteModel dispositivo);
}
