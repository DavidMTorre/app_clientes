import 'package:supabase_flutter/supabase_flutter.dart';

class PerfilRemoteDatasource {
  PerfilRemoteDatasource(this._client);

  final SupabaseClient _client;

  static const _perfilFields = '''
    id,
    numero_documento,
    tipo_documento,
    nombres,
    apellidos,
    fecha_nacimiento,
    estado_civil,
    grado_instruccion,
    telefono,
    email,
    direccion,
    tipo_negocio,
    nombre_negocio,
    actividad_economica_ciiu,
    antiguedad_negocio_meses,
    ingresos_estimados,
    calificacion_sbs,
    num_entidades_sbs,
    deuda_total_sbs,
    asesor_id,
    agencia_id,
    estado,
    en_lista_negra,
    motivo_lista_negra,
    created_at,
    updated_at
  ''';

  static const _dispositivoFields = '''
    id,
    cliente_id,
    token_fcm,
    plataforma,
    activo,
    created_at
  ''';

  Future<Map<String, dynamic>?> obtenerPerfil(String clienteId) async {
    final response = await _client
        .from('clientes')
        .select(_perfilFields)
        .eq('id', clienteId)
        .maybeSingle();

    if (response == null) {
      return null;
    }

    return Map<String, dynamic>.from(response);
  }

  Future<List<Map<String, dynamic>>> obtenerDispositivos(
    String clienteId,
  ) async {
    final response = await _client
        .from('cliente_dispositivos')
        .select(_dispositivoFields)
        .eq('cliente_id', clienteId)
        .order('created_at', ascending: false);

    return response
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
  }
}
