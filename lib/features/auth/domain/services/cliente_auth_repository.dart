import '../models/auth_result.dart';
import '../models/cliente_sesion_model.dart';

abstract class ClienteAuthRepository {
  Future<AuthResult> login({
    required String usuario,
    required String password,
    bool recordarme = false,
  });

  Future<void> logout();

  Future<ClienteSesionModel?> obtenerSesion();

  Future<bool> tieneSesionActiva();

  Future<bool> sesionExpirada();

  Future<void> limpiarSesionExpirada();

  Future<DateTime?> obtenerUltimoLogin();
}
