import 'auth_estado_derivado.dart';
import 'cliente_auth_model.dart';
import 'cliente_sesion_model.dart';

class AuthResult {
  const AuthResult._({
    required this.mensaje,
    required this.estado,
    this.auth,
    this.sesion,
  });

  final String mensaje;
  final AuthEstadoDerivado estado;
  final ClienteAuthModel? auth;
  final ClienteSesionModel? sesion;

  bool get isSuccess => estado == AuthEstadoDerivado.autenticado;

  factory AuthResult.success({
    required String mensaje,
    ClienteAuthModel? auth,
    ClienteSesionModel? sesion,
  }) {
    return AuthResult._(
      mensaje: mensaje,
      estado: AuthEstadoDerivado.autenticado,
      auth: auth,
      sesion: sesion,
    );
  }

  factory AuthResult.failure({
    required String mensaje,
    AuthEstadoDerivado estado = AuthEstadoDerivado.error,
  }) {
    return AuthResult._(
      mensaje: mensaje,
      estado: estado,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AuthResult &&
            mensaje == other.mensaje &&
            estado == other.estado &&
            auth == other.auth &&
            sesion == other.sesion;
  }

  @override
  int get hashCode => Object.hash(mensaje, estado, auth, sesion);
}
