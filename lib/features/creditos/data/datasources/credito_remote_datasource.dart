import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/credito_constants.dart';

class CreditoRemoteDatasource {
  CreditoRemoteDatasource(this._client);

  final SupabaseClient _client;

  static const _selectFields = '''
    id,
    cliente_id,
    numero_credito,
    producto,
    monto_desembolsado,
    plazo_meses,
    tea,
    tipo_cuota,
    garantia,
    estado,
    fecha_desembolso,
    fecha_vencimiento,
    saldo_actual,
    cuotas_total,
    cuotas_pagadas,
    dias_mora,
    monto_vencido
  ''';

  Future<List<Map<String, dynamic>>> obtenerCreditos(String clienteId) async {
    final response = await _client
        .from('creditos')
        .select(_selectFields)
        .eq('cliente_id', clienteId)
        .order('fecha_vencimiento', ascending: true)
        .limit(CreditoConstants.maxVisibleCreditos);

    return response
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
  }

  Future<Map<String, dynamic>?> obtenerDetalleCredito(String creditoId) async {
    final response = await _client
        .from('creditos')
        .select(_selectFields)
        .eq('id', creditoId)
        .maybeSingle();

    if (response == null) {
      return null;
    }

    return Map<String, dynamic>.from(response);
  }
}
