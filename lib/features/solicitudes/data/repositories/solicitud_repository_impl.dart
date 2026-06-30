import '../../../../core/network/network_monitor.dart';
import '../../../auth/domain/services/cliente_auth_repository.dart';
import '../../domain/models/solicitud_form_data.dart';
import '../../domain/models/solicitud_result.dart';
import '../../domain/services/solicitud_repository.dart';
import '../../domain/value_objects/solicitud_form_validator.dart';
import '../datasources/solicitud_remote_datasource.dart';
import '../models/solicitud_mapper_data.dart';

class SolicitudRepositoryImpl implements SolicitudRepository {
  SolicitudRepositoryImpl({
    required this.remoteDatasource,
    required this.authRepository,
    required this.networkMonitor,
  });

  final SolicitudRemoteDatasource remoteDatasource;
  final ClienteAuthRepository authRepository;
  final NetworkMonitor networkMonitor;

  @override
  Future<SolicitudResult> crearSolicitud(SolicitudFormData form) async {
    final validationError = SolicitudFormValidator.validarFormulario(
      monto: form.montoSolicitado,
      destinoCredito: form.destinoCredito,
      tipoNegocio: form.tipoNegocio,
      nombreNegocio: form.nombreNegocio,
    );

    if (validationError != null) {
      return SolicitudResult.failure(
        mensaje: validationError,
        errorTipo: SolicitudErrorTipo.validacion,
      );
    }

    if (!await networkMonitor.isOnline()) {
      return SolicitudResult.failure(
        mensaje:
            'No hay conexión a internet. Verifique su red e intente nuevamente.',
        errorTipo: SolicitudErrorTipo.red,
      );
    }

    final token = await _resolveAccessToken();
    if (token == null) {
      return SolicitudResult.failure(
        mensaje: 'Su sesión ha expirado. Inicie sesión nuevamente.',
        errorTipo: SolicitudErrorTipo.noAutenticado,
      );
    }

    try {
      final response = await remoteDatasource.crearSolicitud(
        accessToken: token,
        body: form.toJsonBody(),
      );

      final solicitud = SolicitudMapperData.toModel(response);
      return SolicitudResult.success(
        mensaje: 'Solicitud registrada correctamente.',
        solicitud: solicitud,
      );
    } on SolicitudRemoteException catch (e) {
      return _mapRemoteException(e);
    } catch (_) {
      return SolicitudResult.failure(
        mensaje: 'Error de conexión con el servidor. Intente más tarde.',
        errorTipo: SolicitudErrorTipo.red,
      );
    }
  }

  @override
  Future<SolicitudResult> obtenerMisSolicitudes() async {
    if (!await networkMonitor.isOnline()) {
      return SolicitudResult.failure(
        mensaje:
            'No hay conexión a internet. Verifique su red e intente nuevamente.',
        errorTipo: SolicitudErrorTipo.red,
      );
    }

    final token = await _resolveAccessToken();
    if (token == null) {
      return SolicitudResult.failure(
        mensaje: 'Su sesión ha expirado. Inicie sesión nuevamente.',
        errorTipo: SolicitudErrorTipo.noAutenticado,
      );
    }

    try {
      final items = await remoteDatasource.obtenerMisSolicitudes(
        accessToken: token,
      );

      final solicitudes = SolicitudMapperData.toModels(items);
      return SolicitudResult.success(
        mensaje: 'Solicitudes cargadas.',
        solicitudes: solicitudes,
      );
    } on SolicitudRemoteException catch (e) {
      return _mapRemoteException(e);
    } catch (_) {
      return SolicitudResult.failure(
        mensaje: 'Error de conexión con el servidor. Intente más tarde.',
        errorTipo: SolicitudErrorTipo.red,
      );
    }
  }

  Future<String?> _resolveAccessToken() async {
    final sesion = await authRepository.obtenerSesion();
    final token = sesion?.tokenSesion;
    if (token == null || token.isEmpty) {
      return null;
    }
    return token;
  }

  SolicitudResult _mapRemoteException(SolicitudRemoteException e) {
    if (e.isUnauthorized) {
      return SolicitudResult.failure(
        mensaje: 'Su sesión ha expirado. Inicie sesión nuevamente.',
        errorTipo: SolicitudErrorTipo.noAutenticado,
      );
    }

    if (e.statusCode == 403) {
      return SolicitudResult.failure(
        mensaje: 'No tiene permiso para realizar esta operación.',
        errorTipo: SolicitudErrorTipo.servidor,
      );
    }

    return SolicitudResult.failure(
      mensaje: 'No se pudo completar la operación. Intente más tarde.',
      errorTipo: SolicitudErrorTipo.servidor,
    );
  }
}
