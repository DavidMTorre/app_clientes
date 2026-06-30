import 'dart:convert';

import '../../domain/models/dispositivo_cliente_model.dart';
import '../../domain/models/perfil_cliente_model.dart';

abstract final class PerfilMapperData {
  static const _perfilKey = 'perfil';
  static const _dispositivosKey = 'dispositivos';

  static PerfilClienteModel toPerfilClienteModel(Map<String, dynamic> data) {
    return PerfilClienteModel(
      id: (data['id'] as String?) ?? '',
      nombres: (data['nombres'] as String?) ?? '',
      apellidos: (data['apellidos'] as String?) ?? '',
      tipoDocumento: (data['tipo_documento'] as String?) ?? 'DNI',
      numeroDocumento: (data['numero_documento'] as String?) ?? '',
      fechaNacimiento: _parseDate(data['fecha_nacimiento']),
      telefono: data['telefono'] as String?,
      email: data['email'] as String?,
      direccion: data['direccion'] as String?,
      estadoCivil: data['estado_civil'] as String?,
      gradoInstruccion: data['grado_instruccion'] as String?,
      tipoNegocio: data['tipo_negocio'] as String?,
      nombreNegocio: data['nombre_negocio'] as String?,
      actividadEconomica: data['actividad_economica_ciiu'] as String?,
      antiguedadNegocioMeses: _toNullableInt(data['antiguedad_negocio_meses']),
      ingresosEstimados: _toNullableDouble(data['ingresos_estimados']),
      calificacionSbs: data['calificacion_sbs'] as String?,
      numEntidadesSbs: _toNullableInt(data['num_entidades_sbs']),
      deudaTotalSbs: _toNullableDouble(data['deuda_total_sbs']),
      estado: (data['estado'] as String?) ?? 'activo',
      enListaNegra: _toBool(data['en_lista_negra']),
      motivoListaNegra: data['motivo_lista_negra'] as String?,
      asesorId: data['asesor_id'] as String?,
      agenciaId: data['agencia_id'] as String?,
      createdAt: _parseDateTime(data['created_at']) ?? DateTime.now(),
      updatedAt: _parseDateTime(data['updated_at']) ?? DateTime.now(),
    );
  }

  static DispositivoClienteModel toDispositivoClienteModel(
    Map<String, dynamic> data,
  ) {
    return DispositivoClienteModel(
      id: (data['id'] as String?) ?? '',
      clienteId: (data['cliente_id'] as String?) ?? '',
      tokenFcm: (data['token_fcm'] as String?) ?? '',
      plataforma: data['plataforma'] as String?,
      activo: _toBool(data['activo'], defaultValue: true),
      createdAt: _parseDateTime(data['created_at']) ?? DateTime.now(),
    );
  }

  static List<DispositivoClienteModel> toDispositivoClienteModels(
    List<Map<String, dynamic>> data,
  ) {
    return data.map(toDispositivoClienteModel).toList(growable: false);
  }

  static Map<String, dynamic> perfilToJson(Map<String, dynamic>? perfil) {
    return {_perfilKey: perfil};
  }

  static Map<String, dynamic>? perfilFromJson(Map<String, dynamic> json) {
    final perfilJson = json[_perfilKey];
    if (perfilJson == null) {
      return null;
    }

    return Map<String, dynamic>.from(perfilJson as Map);
  }

  static Map<String, dynamic> dispositivosToJson(
    List<Map<String, dynamic>> dispositivos,
  ) {
    return {_dispositivosKey: dispositivos};
  }

  static List<Map<String, dynamic>> dispositivosFromJson(
    Map<String, dynamic> json,
  ) {
    final dispositivosJson = json[_dispositivosKey] as List<dynamic>? ?? [];

    return dispositivosJson
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList(growable: false);
  }

  static String encodePerfil(Map<String, dynamic>? perfil) {
    return jsonEncode(perfilToJson(perfil));
  }

  static String encodeDispositivos(List<Map<String, dynamic>> dispositivos) {
    return jsonEncode(dispositivosToJson(dispositivos));
  }

  static Map<String, dynamic>? decodePerfil(String payloadJson) {
    final decoded = jsonDecode(payloadJson) as Map<String, dynamic>;
    return perfilFromJson(decoded);
  }

  static List<Map<String, dynamic>> decodeDispositivos(String payloadJson) {
    final decoded = jsonDecode(payloadJson) as Map<String, dynamic>;
    return dispositivosFromJson(decoded);
  }

  static double? _toNullableDouble(Object? value) {
    if (value == null) {
      return null;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value.toString());
  }

  static int? _toNullableInt(Object? value) {
    if (value == null) {
      return null;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value.toString());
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

    final normalized = value.toString().toLowerCase();
    return normalized == 'true' || normalized == '1';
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

  static DateTime? _parseDate(Object? value) {
    final parsed = _parseDateTime(value);
    if (parsed == null) {
      return null;
    }

    return DateTime(parsed.year, parsed.month, parsed.day);
  }
}
