import 'dart:convert';

import '../../domain/models/credito_detalle_model.dart';
import '../../domain/models/credito_model.dart';

abstract final class CreditoMapperData {
  static const _creditosKey = 'creditos';

  static CreditoModel toCreditoModel(Map<String, dynamic> data) {
    return CreditoModel(
      id: data['id'] as String,
      numeroCredito: (data['numero_credito'] as String?) ?? '',
      producto: (data['producto'] as String?) ?? '',
      estado: (data['estado'] as String?) ?? 'vigente',
      saldoActual: _toDouble(data['saldo_actual']),
      cuotasPagadas: _toInt(data['cuotas_pagadas']),
      cuotasTotal: _toInt(data['cuotas_total']),
      diasMora: _toInt(data['dias_mora']),
      montoVencido: _toDouble(data['monto_vencido']),
      fechaVencimiento: _parseDate(data['fecha_vencimiento']),
    );
  }

  static CreditoDetalleModel toCreditoDetalleModel(Map<String, dynamic> data) {
    return CreditoDetalleModel(
      id: data['id'] as String,
      numeroCredito: (data['numero_credito'] as String?) ?? '',
      producto: (data['producto'] as String?) ?? '',
      montoDesembolsado: _toDouble(data['monto_desembolsado']),
      plazoMeses: _toInt(data['plazo_meses']),
      tea: _toDouble(data['tea']),
      tipoCuota: (data['tipo_cuota'] as String?) ?? 'mensual',
      garantia: (data['garantia'] as String?) ?? 'sin_garantia',
      estado: (data['estado'] as String?) ?? 'vigente',
      fechaDesembolso: _parseDate(data['fecha_desembolso']),
      fechaVencimiento: _parseDate(data['fecha_vencimiento']),
      saldoActual: _toDouble(data['saldo_actual']),
      cuotasTotal: _toInt(data['cuotas_total']),
      cuotasPagadas: _toInt(data['cuotas_pagadas']),
      diasMora: _toInt(data['dias_mora']),
      montoVencido: _toDouble(data['monto_vencido']),
    );
  }

  static List<CreditoModel> toCreditoModels(List<Map<String, dynamic>> data) {
    return data.map(toCreditoModel).toList(growable: false);
  }

  static Map<String, dynamic> toJson(List<Map<String, dynamic>> creditos) {
    return {
      _creditosKey: creditos,
    };
  }

  static List<Map<String, dynamic>> fromJson(Map<String, dynamic> json) {
    final creditosJson = json[_creditosKey] as List<dynamic>? ?? [];

    return creditosJson
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList(growable: false);
  }

  static String encodeCreditos(List<Map<String, dynamic>> creditos) {
    return jsonEncode(toJson(creditos));
  }

  static List<Map<String, dynamic>> decodeCreditos(String payloadJson) {
    final decoded = jsonDecode(payloadJson) as Map<String, dynamic>;
    return fromJson(decoded);
  }

  static CreditoDetalleModel? buscarDetalleEnCache(
    List<Map<String, dynamic>> creditos,
    String creditoId,
  ) {
    for (final credito in creditos) {
      if (credito['id'] == creditoId) {
        return toCreditoDetalleModel(credito);
      }
    }

    return null;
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

  static int _toInt(Object? value) {
    if (value == null) {
      return 0;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value.toString()) ?? 0;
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
