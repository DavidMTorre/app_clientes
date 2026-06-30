import 'dart:convert';

import '../../domain/models/dashboard_alerta_model.dart';
import '../../domain/models/dashboard_campana_model.dart';
import '../../domain/models/dashboard_cliente_model.dart';
import '../../domain/models/dashboard_credito_model.dart';
import '../../domain/models/dashboard_estado_derivado.dart';
import '../../domain/models/dashboard_resumen_model.dart';

abstract final class DashboardMapperData {
  static DashboardClienteModel toClienteModel(Map<String, dynamic> data) {
    return DashboardClienteModel(
      id: data['id'] as String,
      nombres: data['nombres'] as String,
      apellidos: data['apellidos'] as String,
      numeroDocumento: data['numero_documento'] as String,
      telefono: data['telefono'] as String?,
      email: data['email'] as String?,
      estado: (data['estado'] as String?) ?? 'activo',
    );
  }

  static DashboardCreditoModel toCreditoModel(Map<String, dynamic> data) {
    return DashboardCreditoModel(
      id: data['id'] as String,
      numeroCredito: (data['numero_credito'] as String?) ?? '',
      producto: (data['producto'] as String?) ?? '',
      estado: (data['estado'] as String?) ?? 'vigente',
      saldoActual: _toDouble(data['saldo_actual']),
      montoDesembolsado: _toDouble(data['monto_desembolsado']),
      diasMora: _toInt(data['dias_mora']),
      montoVencido: _toDouble(data['monto_vencido']),
      fechaVencimiento: _parseDate(data['fecha_vencimiento']),
    );
  }

  static DashboardCampanaModel toCampanaModel(Map<String, dynamic> data) {
    return DashboardCampanaModel(
      id: data['id'] as String,
      tipo: data['tipo'] as String,
      montoOfertado: _toNullableDouble(data['monto_ofertado']),
      fechaVencimiento: _parseDate(data['fecha_vencimiento']),
      activa: (data['activa'] as bool?) ?? true,
      gestionada: (data['gestionada'] as bool?) ?? false,
    );
  }

  static DashboardAlertaModel toAlertaModel(Map<String, dynamic> data) {
    return DashboardAlertaModel(
      id: data['id'] as String,
      tipoAlerta: data['tipo_alerta'] as String,
      mensaje: (data['mensaje'] as String?) ?? '',
      leida: (data['leida'] as bool?) ?? false,
      fechaCreacion: _parseDateTime(data['created_at']) ?? DateTime.now(),
    );
  }

  static DashboardResumenModel toDashboardResumen({
    DashboardClienteModel? cliente,
    required List<DashboardCreditoModel> creditos,
    required List<DashboardCampanaModel> campanas,
    required List<DashboardAlertaModel> alertas,
    required DashboardEstadoDerivado estado,
    DateTime? ultimaActualizacion,
  }) {
    return DashboardResumenModel(
      cliente: cliente,
      creditos: creditos,
      campanas: campanas,
      alertas: alertas,
      estado: estado,
      ultimaActualizacion: ultimaActualizacion ?? DateTime.now(),
    );
  }

  static Map<String, dynamic> toJson(DashboardResumenModel resumen) {
    return {
      'cliente': resumen.cliente == null ? null : _clienteToJson(resumen.cliente!),
      'creditos': resumen.creditos.map(_creditoToJson).toList(),
      'campanas': resumen.campanas.map(_campanaToJson).toList(),
      'alertas': resumen.alertas.map(_alertaToJson).toList(),
      'estado': resumen.estado.name,
      'ultima_actualizacion': resumen.ultimaActualizacion?.toIso8601String(),
    };
  }

  static DashboardResumenModel fromJson(Map<String, dynamic> json) {
    final clienteJson = json['cliente'];
    final creditosJson = json['creditos'] as List<dynamic>? ?? [];
    final campanasJson = json['campanas'] as List<dynamic>? ?? [];
    final alertasJson = json['alertas'] as List<dynamic>? ?? [];

    return DashboardResumenModel(
      cliente: clienteJson == null
          ? null
          : _clienteFromJson(clienteJson as Map<String, dynamic>),
      creditos: creditosJson
          .map((item) => _creditoFromJson(item as Map<String, dynamic>))
          .toList(),
      campanas: campanasJson
          .map((item) => _campanaFromJson(item as Map<String, dynamic>))
          .toList(),
      alertas: alertasJson
          .map((item) => _alertaFromJson(item as Map<String, dynamic>))
          .toList(),
      estado: _parseEstado(json['estado'] as String?),
      ultimaActualizacion: _parseDateTime(json['ultima_actualizacion']),
    );
  }

  static String encodeResumen(DashboardResumenModel resumen) {
    return jsonEncode(toJson(resumen));
  }

  static DashboardResumenModel decodeResumen(String payloadJson) {
    final decoded = jsonDecode(payloadJson) as Map<String, dynamic>;
    return fromJson(decoded);
  }

  static Map<String, dynamic> _clienteToJson(DashboardClienteModel cliente) {
    return {
      'id': cliente.id,
      'nombres': cliente.nombres,
      'apellidos': cliente.apellidos,
      'numero_documento': cliente.numeroDocumento,
      'telefono': cliente.telefono,
      'email': cliente.email,
      'estado': cliente.estado,
    };
  }

  static DashboardClienteModel _clienteFromJson(Map<String, dynamic> json) {
    return DashboardClienteModel(
      id: json['id'] as String,
      nombres: json['nombres'] as String,
      apellidos: json['apellidos'] as String,
      numeroDocumento: json['numero_documento'] as String,
      telefono: json['telefono'] as String?,
      email: json['email'] as String?,
      estado: json['estado'] as String,
    );
  }

  static Map<String, dynamic> _creditoToJson(DashboardCreditoModel credito) {
    return {
      'id': credito.id,
      'numero_credito': credito.numeroCredito,
      'producto': credito.producto,
      'estado': credito.estado,
      'saldo_actual': credito.saldoActual,
      'monto_desembolsado': credito.montoDesembolsado,
      'dias_mora': credito.diasMora,
      'monto_vencido': credito.montoVencido,
      'fecha_vencimiento': credito.fechaVencimiento?.toIso8601String(),
    };
  }

  static DashboardCreditoModel _creditoFromJson(Map<String, dynamic> json) {
    return DashboardCreditoModel(
      id: json['id'] as String,
      numeroCredito: json['numero_credito'] as String,
      producto: json['producto'] as String,
      estado: json['estado'] as String,
      saldoActual: _toDouble(json['saldo_actual']),
      montoDesembolsado: _toDouble(json['monto_desembolsado']),
      diasMora: _toInt(json['dias_mora']),
      montoVencido: _toDouble(json['monto_vencido']),
      fechaVencimiento: _parseDateTime(json['fecha_vencimiento']),
    );
  }

  static Map<String, dynamic> _campanaToJson(DashboardCampanaModel campana) {
    return {
      'id': campana.id,
      'tipo': campana.tipo,
      'monto_ofertado': campana.montoOfertado,
      'fecha_vencimiento': campana.fechaVencimiento?.toIso8601String(),
      'activa': campana.activa,
      'gestionada': campana.gestionada,
    };
  }

  static DashboardCampanaModel _campanaFromJson(Map<String, dynamic> json) {
    return DashboardCampanaModel(
      id: json['id'] as String,
      tipo: json['tipo'] as String,
      montoOfertado: _toNullableDouble(json['monto_ofertado']),
      fechaVencimiento: _parseDateTime(json['fecha_vencimiento']),
      activa: json['activa'] as bool,
      gestionada: json['gestionada'] as bool,
    );
  }

  static Map<String, dynamic> _alertaToJson(DashboardAlertaModel alerta) {
    return {
      'id': alerta.id,
      'tipo_alerta': alerta.tipoAlerta,
      'mensaje': alerta.mensaje,
      'leida': alerta.leida,
      'created_at': alerta.fechaCreacion.toIso8601String(),
    };
  }

  static DashboardAlertaModel _alertaFromJson(Map<String, dynamic> json) {
    return DashboardAlertaModel(
      id: json['id'] as String,
      tipoAlerta: json['tipo_alerta'] as String,
      mensaje: json['mensaje'] as String,
      leida: json['leida'] as bool,
      fechaCreacion: _parseDateTime(json['created_at']) ?? DateTime.now(),
    );
  }

  static DashboardEstadoDerivado _parseEstado(String? value) {
    if (value == null) {
      return DashboardEstadoDerivado.actualizado;
    }

    return DashboardEstadoDerivado.values.firstWhere(
      (estado) => estado.name == value,
      orElse: () => DashboardEstadoDerivado.actualizado,
    );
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
