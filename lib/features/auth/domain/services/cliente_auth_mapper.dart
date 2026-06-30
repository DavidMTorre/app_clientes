import '../models/auth_estado_derivado.dart';
import '../models/cliente_auth_model.dart';
import '../models/cliente_sesion_model.dart';
import '../session_validator.dart';

class ClienteAuthMapper {
  ClienteAuthMapper._();

  static AuthEstadoDerivado derivarEstado({
    ClienteAuthModel? auth,
    ClienteSesionModel? sesion,
    DateTime? fechaExpiracion,
    DateTime? now,
  }) {
    final currentTime = now ?? DateTime.now();

    if (auth != null && auth.estado == 'bloqueado') {
      return AuthEstadoDerivado.bloqueado;
    }

    if (sesion != null) {
      final expired = fechaExpiracion != null
          ? SessionValidator.isExpiredByDate(
              fechaExpiracion,
              now: currentTime,
            )
          : SessionValidator.isExpired(
              sesion.fechaLogin,
              sesion.recordarme,
              now: currentTime,
            );

      if (expired) {
        return AuthEstadoDerivado.sesionExpirada;
      }
    }

    if (auth != null && auth.estado == 'activo' && sesion != null) {
      return AuthEstadoDerivado.autenticado;
    }

    return AuthEstadoDerivado.noAutenticado;
  }
}
