import 'dart:convert';

import '../../domain/models/credito_preaprobado_model.dart';
import '../../domain/models/oferta_model.dart';

abstract final class OfertaMapperData {
  static const _ofertasKey = 'ofertas';
  static const _preaprobadosKey = 'preaprobados';

  static OfertaModel toOfertaModel(Map<String, dynamic> data) {
    return OfertaModel(
      id: (data['id'] as String?) ?? '',
      asesorId: data['asesor_id'] as String?,
      clienteId: data['cliente_id'] as String?,
      tipo: (data['tipo'] as String?) ?? '',
      montoOfertado: _toNullableDouble(data['monto_ofertado']),
      fechaVencimiento: _parseDate(data['fecha_vencimiento']),
      activa: _toBool(data['activa'], defaultValue: true),
      gestionada: _toBool(data['gestionada']),
      fechaGestion: _parseDateTime(data['fecha_gestion']),
      createdAt: _parseDateTime(data['created_at']) ?? DateTime.now(),
    );
  }

  static CreditoPreaprobadoModel toCreditoPreaprobadoModel(
    Map<String, dynamic> data,
  ) {
    return CreditoPreaprobadoModel(
      id: (data['id'] as String?) ?? '',
      clienteId: (data['cliente_id'] as String?) ?? '',
      asesorId: data['asesor_id'] as String?,
      montoMaximo: _toDouble(data['monto_maximo']),
      plazoSugeridoMeses: _toNullableInt(data['plazo_sugerido_meses']),
      teaReferencial: _toNullableDouble(data['tea_referencial']),
      scoreConfianza: _toInt(data['score_confianza']),
      vigenteEnRegistro: _toBool(data['vigente'], defaultValue: true),
      fechaCalculo: _parseDate(data['fecha_calculo']),
      fechaVencimiento: _parseDate(data['fecha_vencimiento']),
      scoreTransaccional: _toInt(data['score_transaccional']),
      segmento: (data['segmento'] as String?) ?? 'NO_APLICA',
      ingresoPromedioRef: _toNullableDouble(data['ingreso_promedio_ref']),
      createdAt: _parseDateTime(data['created_at']) ?? DateTime.now(),
    );
  }

  static List<OfertaModel> toOfertaModels(List<Map<String, dynamic>> data) {
    return data.map(toOfertaModel).toList(growable: false);
  }

  static List<CreditoPreaprobadoModel> toCreditoPreaprobadoModels(
    List<Map<String, dynamic>> data,
  ) {
    return data.map(toCreditoPreaprobadoModel).toList(growable: false);
  }

  static Map<String, dynamic> ofertasToJson(
    List<Map<String, dynamic>> ofertas,
  ) {
    return {_ofertasKey: ofertas};
  }

  static Map<String, dynamic> preaprobadosToJson(
    List<Map<String, dynamic>> preaprobados,
  ) {
    return {_preaprobadosKey: preaprobados};
  }

  static List<Map<String, dynamic>> ofertasFromJson(Map<String, dynamic> json) {
    final ofertasJson = json[_ofertasKey] as List<dynamic>? ?? [];

    return ofertasJson
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList(growable: false);
  }

  static List<Map<String, dynamic>> preaprobadosFromJson(
    Map<String, dynamic> json,
  ) {
    final preaprobadosJson = json[_preaprobadosKey] as List<dynamic>? ?? [];

    return preaprobadosJson
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList(growable: false);
  }

  static String encodeOfertas(List<Map<String, dynamic>> ofertas) {
    return jsonEncode(ofertasToJson(ofertas));
  }

  static String encodePreaprobados(List<Map<String, dynamic>> preaprobados) {
    return jsonEncode(preaprobadosToJson(preaprobados));
  }

  static List<Map<String, dynamic>> decodeOfertas(String payloadJson) {
    final decoded = jsonDecode(payloadJson) as Map<String, dynamic>;
    return ofertasFromJson(decoded);
  }

  static List<Map<String, dynamic>> decodePreaprobados(String payloadJson) {
    final decoded = jsonDecode(payloadJson) as Map<String, dynamic>;
    return preaprobadosFromJson(decoded);
  }

  static double _toDouble(Object? value) {
    if (value == null) {
      return 0;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value.toString()) ?? 0;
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

  static int _toInt(Object? value) {
    if (value == null) {
      return 0;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value.toString()) ?? 0;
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
