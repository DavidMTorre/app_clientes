import 'package:flutter_test/flutter_test.dart';

import 'package:app_clientes/features/notificaciones/data/models/notificacion_mapper_data.dart';
import 'package:app_clientes/features/notificaciones/domain/models/dispositivo_cliente_model.dart';
import 'package:app_clientes/features/notificaciones/domain/models/notificacion_model.dart';

void main() {
  group('NotificacionMapperData', () {
    final sampleRemote = {
      'id': 'notif-1',
      'cliente_id': 'cliente-1',
      'titulo': 'Pago recibido',
      'mensaje': 'Tu pago fue registrado correctamente.',
      'leida': false,
      'fecha_envio': '2026-06-19T10:30:00.000',
    };

    test('mapRemote mapea notificación desde Supabase', () {
      final notificacion = NotificacionMapperData.mapRemote(sampleRemote);

      expect(notificacion, isA<NotificacionModel>());
      expect(notificacion.id, 'notif-1');
      expect(notificacion.titulo, 'Pago recibido');
      expect(notificacion.estaLeida, isFalse);
    });

    test('mapLocal mapea fila SQLite', () {
      final notificacion = NotificacionMapperData.mapLocal({
        'id': 'notif-1',
        'cliente_id': 'cliente-1',
        'titulo': 'Recordatorio',
        'mensaje': 'Tienes un pago pendiente.',
        'leida': 1,
        'fecha_envio': '2026-06-19T10:30:00.000',
        'ultima_actualizacion': '2026-06-19T12:00:00.000',
      });

      expect(notificacion.estaLeida, isTrue);
      expect(notificacion.mensaje, 'Tienes un pago pendiente.');
    });

    test('toDispositivoClienteModel mapea dispositivo remoto', () {
      final dispositivo = NotificacionMapperData.toDispositivoClienteModel({
        'id': 'disp-1',
        'cliente_id': 'cliente-1',
        'token_fcm': 'token-abc',
        'plataforma': 'android',
        'activo': true,
        'created_at': '2026-06-01T08:00:00.000',
      });

      expect(dispositivo, isA<DispositivoClienteModel>());
      expect(dispositivo.tokenFcm, 'token-abc');
      expect(dispositivo.plataforma, 'android');
      expect(dispositivo.activo, isTrue);
    });

    test('encodeNotificaciones y decodeNotificaciones conservan datos', () {
      final payload = NotificacionMapperData.encodeNotificaciones([sampleRemote]);
      final decoded = NotificacionMapperData.decodeNotificaciones(payload);

      expect(decoded.length, 1);
      expect(decoded.first['id'], 'notif-1');
      expect(decoded.first['titulo'], 'Pago recibido');
    });

    test('maneja valores null con defaults seguros', () {
      final notificacion = NotificacionMapperData.mapRemote({
        'id': 'notif-2',
        'cliente_id': 'cliente-1',
        'titulo': 'Aviso',
        'mensaje': 'Mensaje',
        'leida': null,
        'fecha_envio': null,
      });

      expect(notificacion.leida, isFalse);
      expect(notificacion.fechaEnvio, isNotNull);
    });

    test('encodePayload y decodePayload para operaciones pendientes', () {
      const payload = {
        'notificacion_id': 'notif-1',
        'cliente_id': 'cliente-1',
      };

      final encoded = NotificacionMapperData.encodePayload(payload);
      final decoded = NotificacionMapperData.decodePayload(encoded);

      expect(decoded['notificacion_id'], 'notif-1');
      expect(decoded['cliente_id'], 'cliente-1');
    });
  });
}
