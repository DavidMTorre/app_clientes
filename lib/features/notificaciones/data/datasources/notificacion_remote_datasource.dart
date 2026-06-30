import 'package:supabase_flutter/supabase_flutter.dart';

class NotificacionRemoteDatasource {
  NotificacionRemoteDatasource(this._client);

  final SupabaseClient _client;

  static const _notificacionFields = '''
    id,
    cliente_id,
    titulo,
    mensaje,
    leida,
    fecha_envio
  ''';

  static const _dispositivoFields = '''
    id,
    cliente_id,
    token_fcm,
    plataforma,
    activo,
    created_at
  ''';

  Future<List<Map<String, dynamic>>> obtenerNotificaciones(
    String clienteId,
  ) async {
    final response = await _client
        .from('cliente_notificaciones')
        .select(_notificacionFields)
        .eq('cliente_id', clienteId)
        .order('fecha_envio', ascending: false);

    return response
        .map((item) => Map<String, dynamic>.from(item))
        .toList(growable: false);
  }

  Future<void> marcarComoLeida(String notificacionId) async {
    await _client
        .from('cliente_notificaciones')
        .update({'leida': true})
        .eq('id', notificacionId);
  }

  Future<void> marcarTodasComoLeidas(String clienteId) async {
    await _client
        .from('cliente_notificaciones')
        .update({'leida': true})
        .eq('cliente_id', clienteId);
  }

  Future<Map<String, dynamic>> registrarDispositivo({
    required String clienteId,
    required String tokenFcm,
    required String plataforma,
  }) async {
    final existentePorToken = await _client
        .from('cliente_dispositivos')
        .select(_dispositivoFields)
        .eq('token_fcm', tokenFcm)
        .maybeSingle();

    if (existentePorToken != null) {
      final response = await _client
          .from('cliente_dispositivos')
          .update({
            'cliente_id': clienteId,
            'plataforma': plataforma,
            'activo': true,
          })
          .eq('id', existentePorToken['id'])
          .select(_dispositivoFields)
          .single();

      await _desactivarOtrosDispositivos(
        clienteId: clienteId,
        dispositivoActivoId: response['id'] as String,
      );

      return Map<String, dynamic>.from(response);
    }

    await _desactivarOtrosDispositivos(clienteId: clienteId);

    final response = await _client
        .from('cliente_dispositivos')
        .insert({
          'cliente_id': clienteId,
          'token_fcm': tokenFcm,
          'plataforma': plataforma,
          'activo': true,
        })
        .select(_dispositivoFields)
        .single();

    return Map<String, dynamic>.from(response);
  }

  Future<Map<String, dynamic>> actualizarToken({
    required String dispositivoId,
    required String tokenFcm,
    required String plataforma,
  }) async {
    final response = await _client
        .from('cliente_dispositivos')
        .update({
          'token_fcm': tokenFcm,
          'plataforma': plataforma,
          'activo': true,
        })
        .eq('id', dispositivoId)
        .select(_dispositivoFields)
        .single();

    return Map<String, dynamic>.from(response);
  }

  Future<Map<String, dynamic>?> obtenerDispositivo(String clienteId) async {
    final response = await _client
        .from('cliente_dispositivos')
        .select(_dispositivoFields)
        .eq('cliente_id', clienteId)
        .eq('activo', true)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();

    if (response == null) {
      return null;
    }

    return Map<String, dynamic>.from(response);
  }

  Future<void> _desactivarOtrosDispositivos({
    required String clienteId,
    String? dispositivoActivoId,
  }) async {
    var query = _client
        .from('cliente_dispositivos')
        .update({'activo': false})
        .eq('cliente_id', clienteId);

    if (dispositivoActivoId != null) {
      query = query.neq('id', dispositivoActivoId);
    }

    await query;
  }
}
