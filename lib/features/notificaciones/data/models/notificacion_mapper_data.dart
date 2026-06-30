import 'dart:convert';

import '../../domain/models/dispositivo_cliente_model.dart';
import '../../domain/models/notificacion_model.dart';

abstract final class NotificacionMapperData {
  static const tipoMarcarLeida = 'marcar_leida';
  static const tipoMarcarTodas = 'marcar_todas';

  static NotificacionModel toNotificacionModel(Map<String, dynamic> data) {
    return mapRemote(data);
  }

  static DispositivoClienteModel toDispositivoClienteModel(
    Map<String, dynamic> data,
  ) {
    return DispositivoClienteModel(
      id: data['id'] as String? ?? data['cliente_id'] as String,
      clienteId: data['cliente_id'] as String,
      tokenFcm: data['token_fcm'] as String,
      plataforma: data['plataforma'] as String?,
      activo: _toBool(data['activo'], defaultValue: true),
      createdAt: _parseDateTime(data['created_at']) ?? DateTime.now(),
    );
  }

  static NotificacionModel mapRemote(Map<String, dynamic> data) {
    return NotificacionModel(
      id: data['id'] as String,
      clienteId: data['cliente_id'] as String,
      titulo: data['titulo'] as String,
      mensaje: data['mensaje'] as String,
      leida: _toBool(data['leida']),
      fechaEnvio: _parseDateTime(data['fecha_envio']) ?? DateTime.now(),
    );
  }

  static NotificacionModel mapLocal(Map<String, dynamic> row) {
    return NotificacionModel(
      id: row['id'] as String,
      clienteId: row['cliente_id'] as String,
      titulo: row['titulo'] as String,
      mensaje: row['mensaje'] as String,
      leida: _toBool(row['leida']),
      fechaEnvio: _parseDateTime(row['fecha_envio']) ?? DateTime.now(),
    );
  }

  static Map<String, dynamic> mapLocalRow({
    required Map<String, dynamic> remote,
    required DateTime ultimaActualizacion,
  }) {
    return {
      'id': remote['id'],
      'cliente_id': remote['cliente_id'],
      'titulo': remote['titulo'],
      'mensaje': remote['mensaje'],
      'leida': _toBool(remote['leida']) ? 1 : 0,
      'fecha_envio': _formatDateTime(remote['fecha_envio']),
      'ultima_actualizacion': ultimaActualizacion.toIso8601String(),
    };
  }

  static List<NotificacionModel> toNotificacionModels(
    List<Map<String, dynamic>> data, {
    required bool fromLocal,
  }) {
    return data
        .map((item) => fromLocal ? mapLocal(item) : mapRemote(item))
        .toList(growable: false);
  }

  static String encodeNotificaciones(List<Map<String, dynamic>> notificaciones) {
    return jsonEncode(notificaciones);
  }

  static List<Map<String, dynamic>> decodeNotificaciones(String payloadJson) {
    final decoded = jsonDecode(payloadJson) as List<dynamic>;

    return decoded
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList(growable: false);
  }

  static String encodePayload(Map<String, dynamic> payload) {
    return jsonEncode(payload);
  }

  static Map<String, dynamic> decodePayload(String payloadJson) {
    return Map<String, dynamic>.from(jsonDecode(payloadJson) as Map);
  }

  static bool _toBool(Object? value, {bool defaultValue = false}) {
    if (value == null) {
      return defaultValue;
    }

    if (value is bool) {
      return value;
    }

    if (value is num) {
      return value != 0;
    }

    return value.toString() == '1' || value.toString().toLowerCase() == 'true';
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

  static String _formatDateTime(Object? value) {
    final parsed = _parseDateTime(value);
    return (parsed ?? DateTime.now()).toIso8601String();
  }
}
