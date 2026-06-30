import '../../domain/models/auth_estado_derivado.dart';
import '../../domain/models/cliente_sesion_model.dart';

enum AuthUiEstadoDerivado {
  cargando,
  autenticado,
  noAutenticado,
  bloqueado,
  sesionExpirada,
  offline,
  error,
}

class AuthState {
  const AuthState({
    required this.isLoading,
    required this.sesion,
    required this.estadoDominio,
    required this.estadoUi,
    required this.mensaje,
    required this.recordarme,
    required this.ultimaActualizacion,
    required this.ultimoLogin,
  });

  final bool isLoading;
  final ClienteSesionModel? sesion;
  final AuthEstadoDerivado estadoDominio;
  final AuthUiEstadoDerivado estadoUi;
  final String? mensaje;
  final bool recordarme;
  final DateTime? ultimaActualizacion;
  final DateTime? ultimoLogin;

  factory AuthState.initial() {
    return const AuthState(
      isLoading: false,
      sesion: null,
      estadoDominio: AuthEstadoDerivado.noAutenticado,
      estadoUi: AuthUiEstadoDerivado.noAutenticado,
      mensaje: null,
      recordarme: false,
      ultimaActualizacion: null,
      ultimoLogin: null,
    );
  }

  AuthState copyWith({
    bool? isLoading,
    ClienteSesionModel? sesion,
    AuthEstadoDerivado? estadoDominio,
    AuthUiEstadoDerivado? estadoUi,
    String? mensaje,
    bool? recordarme,
    DateTime? ultimaActualizacion,
    DateTime? ultimoLogin,
    bool clearSesion = false,
    bool clearMensaje = false,
    bool clearUltimaActualizacion = false,
    bool clearUltimoLogin = false,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      sesion: clearSesion ? null : (sesion ?? this.sesion),
      estadoDominio: estadoDominio ?? this.estadoDominio,
      estadoUi: estadoUi ?? this.estadoUi,
      mensaje: clearMensaje ? null : (mensaje ?? this.mensaje),
      recordarme: recordarme ?? this.recordarme,
      ultimaActualizacion: clearUltimaActualizacion
          ? null
          : (ultimaActualizacion ?? this.ultimaActualizacion),
      ultimoLogin:
          clearUltimoLogin ? null : (ultimoLogin ?? this.ultimoLogin),
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AuthState &&
            isLoading == other.isLoading &&
            sesion == other.sesion &&
            estadoDominio == other.estadoDominio &&
            estadoUi == other.estadoUi &&
            mensaje == other.mensaje &&
            recordarme == other.recordarme &&
            ultimaActualizacion == other.ultimaActualizacion &&
            ultimoLogin == other.ultimoLogin;
  }

  @override
  int get hashCode => Object.hash(
        isLoading,
        sesion,
        estadoDominio,
        estadoUi,
        mensaje,
        recordarme,
        ultimaActualizacion,
        ultimoLogin,
      );
}
