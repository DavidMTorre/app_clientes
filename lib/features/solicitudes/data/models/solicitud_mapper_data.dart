import '../../domain/models/solicitud_model.dart';
import '../../domain/services/solicitud_mapper.dart';

abstract final class SolicitudMapperData {
  static SolicitudModel toModel(Map<String, dynamic> data) {
    return SolicitudModel(
      id: data['id']?.toString() ?? '',
      numeroExpediente: data['numero_expediente']?.toString() ?? '—',
      montoSolicitado: _toDouble(data['monto_solicitado']),
      plazoMeses: _toInt(data['plazo_meses']),
      teaReferencial: _toNullableDouble(data['tea_referencial']),
      cuotaEstimada: _toNullableDouble(data['cuota_estimada']),
      estado: data['estado']?.toString() ?? '',
      estadoDerivado: SolicitudMapper.derivarEstado(data['estado']?.toString()),
      destinoCredito: data['destino_credito']?.toString(),
      garantia: data['garantia']?.toString(),
      fechaCreacion: _parseDateTime(data['created_at'] ?? data['fecha_creacion']),
    );
  }

  static List<SolicitudModel> toModels(List<dynamic> items) {
    return items
        .whereType<Map<String, dynamic>>()
        .map(toModel)
        .toList(growable: false);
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
    if (value is int) {
      return value;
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
}
