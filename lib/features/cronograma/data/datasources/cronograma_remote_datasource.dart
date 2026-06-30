import 'package:supabase_flutter/supabase_flutter.dart';

class CronogramaRemoteDatasource {
  CronogramaRemoteDatasource(this._client);

  final SupabaseClient _client;

  static const _cuotaFields = '''
    id,
    credito_id,
    cliente_id,
    numero_cuota,
    fecha_vencimiento,
    monto_cuota,
    monto_capital,
    monto_interes,
    monto_mora,
    otros_cargos,
    saldo_capital,
    estado,
    monto_pagado,
    fecha_pago,
    dias_mora,
    notificada,
    fecha_ultima_notificacion,
    created_at,
    updated_at
  ''';

  static const _pagoFields = '''
    id,
    credito_id,
    cliente_id,
    cuota_id,
    numero_cuota,
    monto_pagado,
    monto_capital,
    monto_interes,
    monto_mora,
    fecha_pago,
    medio_pago,
    canal,
    referencia_externa,
    estado,
    observaciones,
    created_at,
    updated_at
  ''';

  Future<List<Map<String, dynamic>>> obtenerCronogramaCuotas(
    String clienteId,
  ) async {
    final response = await _client
        .from('cronograma_cuotas')
        .select(_cuotaFields)
        .eq('cliente_id', clienteId)
        .order('numero_cuota', ascending: true);

    return response
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
  }

  Future<List<Map<String, dynamic>>> obtenerPagos(String clienteId) async {
    final response = await _client
        .from('pagos')
        .select(_pagoFields)
        .eq('cliente_id', clienteId)
        .order('fecha_pago', ascending: false);

    return response
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
  }
}
