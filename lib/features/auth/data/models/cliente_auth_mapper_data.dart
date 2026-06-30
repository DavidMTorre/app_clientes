import 'package:uuid/uuid.dart';

import '../../domain/models/cliente_auth_model.dart';
import '../../domain/models/cliente_sesion_model.dart';
import '../../domain/session_validator.dart';

abstract final class ClienteAuthMapperData {
  static const _uuid = Uuid();

  static ClienteAuthModel toAuthModel(Map<String, dynamic> data) {
    return ClienteAuthModel(
      id: data['id'] as String? ?? data['cliente_id'] as String,
      clienteId: data['cliente_id'] as String,
      usuario: data['usuario'] as String,
      estado: data['estado'] as String? ?? 'activo',
      ultimoLogin: _parseDateTime(data['ultimo_login']),
    );
  }

  static ClienteAuthModel toAuthModelFromCoreLogin(Map<String, dynamic> data) {
    return ClienteAuthModel(
      id: data['cliente_id'] as String,
      clienteId: data['cliente_id'] as String,
      usuario: data['usuario'] as String,
      estado: 'activo',
      ultimoLogin: DateTime.now(),
    );
  }

  static ClienteSesionModel toSesionModel({
    required Map<String, dynamic> data,
    required bool recordarme,
    DateTime? fechaLogin,
    String? tokenSesion,
  }) {
    return ClienteSesionModel(
      clienteId: data['cliente_id'] as String,
      usuario: data['usuario'] as String,
      tokenSesion: tokenSesion ??
          data['access_token'] as String? ??
          _uuid.v4(),
      fechaLogin: fechaLogin ?? DateTime.now(),
      recordarme: recordarme,
    );
  }

  static ClienteSesionModel sesionFromLocalMap(Map<String, dynamic> row) {
    return ClienteSesionModel(
      clienteId: row['cliente_id'] as String,
      usuario: row['usuario'] as String,
      tokenSesion: row['token_sesion'] as String,
      fechaLogin: DateTime.parse(row['fecha_login'] as String),
      recordarme: (row['recordarme'] as int) == 1,
    );
  }

  static Map<String, Object?> sesionToLocalMap(
    ClienteSesionModel sesion, {
    DateTime? fechaExpiracion,
    DateTime? ultimoLogin,
  }) {
    final expiration = fechaExpiracion ??
        SessionValidator.calculateExpiration(
          sesion.fechaLogin,
          sesion.recordarme,
        );

    return {
      'cliente_id': sesion.clienteId,
      'usuario': sesion.usuario,
      'token_sesion': sesion.tokenSesion,
      'fecha_login': sesion.fechaLogin.toIso8601String(),
      'recordarme': sesion.recordarme ? 1 : 0,
      'fecha_expiracion': expiration.toIso8601String(),
      'ultimo_login': ultimoLogin?.toIso8601String(),
    };
  }

  static DateTime? fechaExpiracionFromLocalMap(Map<String, dynamic> row) {
    final value = row['fecha_expiracion'] as String?;
    if (value == null || value.isEmpty) {
      return null;
    }

    return DateTime.tryParse(value);
  }

  static DateTime? ultimoLoginFromLocalMap(Map<String, dynamic> row) {
    return _parseDateTime(row['ultimo_login']);
  }

  static DateTime? _parseDateTime(Object? value) {
    if (value == null) {
      return null;
    }

    if (value is DateTime) {
      return value;
    }

    return DateTime.tryParse(value.toString());
  }
}
