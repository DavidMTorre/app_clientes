import 'package:supabase_flutter/supabase_flutter.dart';

class OfertaRemoteDatasource {
  OfertaRemoteDatasource(this._client);

  final SupabaseClient _client;

  static const _ofertaFields = '''
    id,
    asesor_id,
    cliente_id,
    tipo,
    monto_ofertado,
    fecha_vencimiento,
    activa,
    gestionada,
    fecha_gestion,
    created_at
  ''';

  static const _preaprobadoFields = '''
    id,
    cliente_id,
    asesor_id,
    monto_maximo,
    plazo_sugerido_meses,
    tea_referencial,
    score_confianza,
    vigente,
    fecha_calculo,
    fecha_vencimiento,
    score_transaccional,
    segmento,
    ingreso_promedio_ref,
    created_at
  ''';

  Future<List<Map<String, dynamic>>> obtenerOfertas(String clienteId) async {
    final response = await _client
        .from('campanas_activas')
        .select(_ofertaFields)
        .eq('cliente_id', clienteId)
        .order('fecha_vencimiento', ascending: true);

    return response
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
  }

  Future<List<Map<String, dynamic>>> obtenerPreaprobados(
    String clienteId,
  ) async {
    final response = await _client
        .from('creditos_preaprobados')
        .select(_preaprobadoFields)
        .eq('cliente_id', clienteId)
        .order('fecha_vencimiento', ascending: true);

    return response
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
  }
}
