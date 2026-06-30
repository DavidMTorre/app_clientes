import '../../../../core/network/network_monitor.dart';
import '../../domain/models/auth_estado_derivado.dart';
import '../../domain/models/auth_result.dart';
import '../../domain/models/cliente_sesion_model.dart';
import '../../domain/services/cliente_auth_repository.dart';
import '../../domain/value_objects/cliente_auth_validator.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/cliente_auth_mapper_data.dart';

class ClienteAuthRepositoryImpl implements ClienteAuthRepository {
  ClienteAuthRepositoryImpl({
    required this.localDatasource,
    required this.remoteDatasource,
    required this.networkMonitor,
  });

  final AuthLocalDatasource localDatasource;
  final AuthRemoteDatasource remoteDatasource;
  final NetworkMonitor networkMonitor;

  @override
  Future<AuthResult> login({
    required String usuario,
    required String password,
    bool recordarme = false,
  }) async {
    final validationError = ClienteAuthValidator.validarCredenciales(
      usuario: usuario,
      password: password,
    );

    if (validationError != null) {
      return AuthResult.failure(
        mensaje: validationError,
        estado: AuthEstadoDerivado.error,
      );
    }

    final isOnline = await networkMonitor.isOnline();
    if (!isOnline) {
      return AuthResult.failure(
        mensaje:
            'No hay conexión a internet. Verifique su red e intente nuevamente.',
        estado: AuthEstadoDerivado.error,
      );
    }

    try {
      final remoteData = await remoteDatasource.login(
        usuario: usuario.trim(),
        password: password,
      );

      if (remoteData == null) {
        return AuthResult.failure(
          mensaje: 'Usuario o contraseña incorrectos.',
          estado: AuthEstadoDerivado.noAutenticado,
        );
      }

      if (remoteData[AuthRemoteKeys.credencialesInvalidas] == true) {
        return AuthResult.failure(
          mensaje: 'Usuario o contraseña incorrectos.',
          estado: AuthEstadoDerivado.noAutenticado,
        );
      }

      if (remoteData[AuthRemoteKeys.usuarioNoActivo] == true) {
        return AuthResult.failure(
          mensaje: 'Usuario no activo.',
          estado: AuthEstadoDerivado.bloqueado,
        );
      }

      final auth = ClienteAuthMapperData.toAuthModelFromCoreLogin(remoteData);
      final sesion = ClienteAuthMapperData.toSesionModel(
        data: remoteData,
        recordarme: recordarme,
        tokenSesion: remoteData['access_token'] as String,
      );

      final ultimoLogin = auth.ultimoLogin ?? DateTime.now();
      await localDatasource.guardarSesion(
        sesion,
        ultimoLogin: ultimoLogin,
      );

      return AuthResult.success(
        mensaje: 'Inicio de sesión exitoso',
        auth: auth.copyWith(ultimoLogin: ultimoLogin),
        sesion: sesion,
      );
    } on AuthRemoteNetworkException {
      return AuthResult.failure(
        mensaje: 'Error de conexión con el servidor. Intente más tarde.',
        estado: AuthEstadoDerivado.error,
      );
    } catch (_) {
      return AuthResult.failure(
        mensaje: 'Error de conexión con el servidor. Intente más tarde.',
        estado: AuthEstadoDerivado.error,
      );
    }
  }

  @override
  Future<void> logout() async {
    await localDatasource.eliminarSesion();
  }

  @override
  Future<ClienteSesionModel?> obtenerSesion() async {
    if (await sesionExpirada()) {
      await limpiarSesionExpirada();
      return null;
    }

    return localDatasource.obtenerSesion();
  }

  @override
  Future<bool> tieneSesionActiva() async {
    if (await sesionExpirada()) {
      return false;
    }

    return localDatasource.tieneSesion();
  }

  @override
  Future<bool> sesionExpirada() {
    return localDatasource.sesionExpirada();
  }

  @override
  Future<void> limpiarSesionExpirada() {
    return localDatasource.eliminarSesion();
  }

  @override
  Future<DateTime?> obtenerUltimoLogin() async {
    final record = await localDatasource.obtenerSesionLocal();
    return record?.ultimoLogin;
  }
}
