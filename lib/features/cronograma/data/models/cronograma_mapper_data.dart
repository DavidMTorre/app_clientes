import 'dart:convert';

import '../../domain/models/cuota_model.dart';
import '../../domain/models/pago_model.dart';

abstract final class CronogramaMapperData {
  static const _cuotasKey = 'cuotas';
  static const _pagosKey = 'pagos';

  static CuotaModel toCuotaModel(Map<String, dynamic> data) {
    return CuotaModel(
      id: data['id'] as String,
      creditoId: data['credito_id'] as String,
      clienteId: data['cliente_id'] as String,
      numeroCuota: _toInt(data['numero_cuota']),
      fechaVencimiento: _parseDate(data['fecha_vencimiento']) ?? DateTime.now(),
      montoCuota: _toDouble(data['monto_cuota']),
      montoCapital: _toDouble(data['monto_capital']),
      montoInteres: _toDouble(data['monto_interes']),
      montoMora: _toDouble(data['monto_mora']),
      otrosCargos: _toDouble(data['otros_cargos']),
      saldoCapital: _toNullableDouble(data['saldo_capital']),
      estado: (data['estado'] as String?) ?? 'pendiente',
      montoPagado: _toDouble(data['monto_pagado']),
      fechaPago: _parseDate(data['fecha_pago']),
      diasMora: _toInt(data['dias_mora']),
      notificada: _toBool(data['notificada']),
      fechaUltimaNotificacion: _parseDateTime(data['fecha_ultima_notificacion']),
      createdAt: _parseDateTime(data['created_at']) ?? DateTime.now(),
      updatedAt: _parseDateTime(data['updated_at']) ?? DateTime.now(),
    );
  }

  static PagoModel toPagoModel(Map<String, dynamic> data) {
    return PagoModel(
      id: data['id'] as String,
      creditoId: data['credito_id'] as String,
      clienteId: data['cliente_id'] as String,
      cuotaId: data['cuota_id'] as String?,
      numeroCuota: _toNullableInt(data['numero_cuota']),
      montoPagado: _toDouble(data['monto_pagado']),
      montoCapital: _toDouble(data['monto_capital']),
      montoInteres: _toDouble(data['monto_interes']),
      montoMora: _toDouble(data['monto_mora']),
      fechaPago: _parseDateTime(data['fecha_pago']) ?? DateTime.now(),
      medioPago: data['medio_pago'] as String?,
      canal: data['canal'] as String?,
      referenciaExterna: data['referencia_externa'] as String?,
      estado: (data['estado'] as String?) ?? 'confirmado',
      observaciones: data['observaciones'] as String?,
      createdAt: _parseDateTime(data['created_at']) ?? DateTime.now(),
      updatedAt: _parseDateTime(data['updated_at']) ?? DateTime.now(),
    );
  }

  static List<CuotaModel> toCuotaModels(List<Map<String, dynamic>> data) {
    return data.map(toCuotaModel).toList(growable: false);
  }

  static List<PagoModel> toPagoModels(List<Map<String, dynamic>> data) {
    return data.map(toPagoModel).toList(growable: false);
  }

  static Map<String, dynamic> cuotasToJson(List<Map<String, dynamic>> cuotas) {
    return {_cuotasKey: cuotas};
  }

  static Map<String, dynamic> pagosToJson(List<Map<String, dynamic>> pagos) {
    return {_pagosKey: pagos};
  }

  static List<Map<String, dynamic>> cuotasFromJson(Map<String, dynamic> json) {
    final cuotasJson = json[_cuotasKey] as List<dynamic>? ?? [];

    return cuotasJson
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList(growable: false);
  }

  static List<Map<String, dynamic>> pagosFromJson(Map<String, dynamic> json) {
    final pagosJson = json[_pagosKey] as List<dynamic>? ?? [];

    return pagosJson
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList(growable: false);
  }

  static String encodeCuotas(List<Map<String, dynamic>> cuotas) {
    return jsonEncode(cuotasToJson(cuotas));
  }

  static String encodePagos(List<Map<String, dynamic>> pagos) {
    return jsonEncode(pagosToJson(pagos));
  }

  static List<Map<String, dynamic>> decodeCuotas(String payloadJson) {
    final decoded = jsonDecode(payloadJson) as Map<String, dynamic>;
    return cuotasFromJson(decoded);
  }

  static List<Map<String, dynamic>> decodePagos(String payloadJson) {
    final decoded = jsonDecode(payloadJson) as Map<String, dynamic>;
    return pagosFromJson(decoded);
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
