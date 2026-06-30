import 'package:flutter_test/flutter_test.dart';

import 'package:app_clientes/features/notificaciones/domain/models/notificacion_estado_derivado.dart';
import 'package:app_clientes/features/notificaciones/domain/models/notificacion_model.dart';
import 'package:app_clientes/features/notificaciones/domain/models/notificacion_result.dart';
import 'package:app_clientes/features/notificaciones/domain/models/notificaciones_resumen_model.dart';
import 'package:app_clientes/features/notificaciones/domain/services/notificacion_mapper.dart';

void main() {
  group('NotificacionModel getters', () {
    test('estaLeida refleja campo leida', () {
      final notificacionLeida = NotificacionModel(
        id: '1',
        clienteId: 'cliente-1',
        titulo: 'Pago recibido',
        mensaje: 'Tu pago fue registrado.',
        leida: true,
        fechaEnvio: DateTime(2026, 6, 19, 10),
      );

      expect(notificacionLeida.estaLeida, isTrue);
    });

    test('estaLeida es false cuando no fue leída', () {
      final notificacion = NotificacionModel(
        id: '2',
        clienteId: 'cliente-1',
        titulo: 'Recordatorio',
        mensaje: 'Tienes un pago pendiente.',
        leida: false,
        fechaEnvio: DateTime(2026, 6, 19, 10),
      );

      expect(notificacion.estaLeida, isFalse);
    });
  });

  group('NotificacionesResumenModel getters', () {
    test('tieneNoLeidas cuando hay pendientes', () {
      const resumen = NotificacionesResumenModel(
        notificaciones: [],
        total: 5,
        noLeidas: 2,
        leidas: 3,
        estado: NotificacionEstadoDerivado.actualizado,
      );

      expect(resumen.tieneNoLeidas, isTrue);
      expect(resumen.porcentajeLeidas, 60);
    });

    test('porcentajeLeidas evita división por cero', () {
      const resumen = NotificacionesResumenModel(
        notificaciones: [],
        total: 0,
        noLeidas: 0,
        leidas: 0,
        estado: NotificacionEstadoDerivado.sinDatos,
      );

      expect(resumen.tieneNoLeidas, isFalse);
      expect(resumen.porcentajeLeidas, 0);
    });
  });

  group('NotificacionResult', () {
    test('success marca operación exitosa', () {
      final result = NotificacionResult.success(
        mensaje: 'Notificaciones sincronizadas correctamente.',
      );

      expect(result.esExitoso, isTrue);
      expect(result.success, isTrue);
      expect(result.mensaje, 'Notificaciones sincronizadas correctamente.');
      expect(result.estado, NotificacionEstadoDerivado.actualizado);
    });

    test('failure marca operación fallida', () {
      final result = NotificacionResult.failure(
        mensaje: 'Error al sincronizar notificaciones.',
      );

      expect(result.esExitoso, isFalse);
      expect(result.success, isFalse);
      expect(result.mensaje, 'Error al sincronizar notificaciones.');
      expect(result.estado, NotificacionEstadoDerivado.error);
    });
  });

  group('NotificacionEstadoDerivado extensiones', () {
    test('esValido incluye actualizado, desactualizado y offline', () {
      expect(NotificacionEstadoDerivado.actualizado.esValido, isTrue);
      expect(NotificacionEstadoDerivado.desactualizado.esValido, isTrue);
      expect(NotificacionEstadoDerivado.offline.esValido, isTrue);
      expect(NotificacionEstadoDerivado.sinDatos.esValido, isFalse);
      expect(NotificacionEstadoDerivado.error.esValido, isFalse);
    });

    test('requiereSync incluye desactualizado y offline', () {
      expect(NotificacionEstadoDerivado.desactualizado.requiereSync, isTrue);
      expect(NotificacionEstadoDerivado.offline.requiereSync, isTrue);
      expect(NotificacionEstadoDerivado.actualizado.requiereSync, isFalse);
    });
  });

  group('NotificacionMapper.derivarEstado', () {
    test('prioriza errorSync', () {
      const input = NotificacionDerivacionInput(
        online: true,
        tieneDatos: true,
        syncExitosa: true,
        errorSync: true,
      );

      expect(
        NotificacionMapper.derivarEstado(input),
        NotificacionEstadoDerivado.error,
      );
    });

    test('retorna sinDatos cuando no hay información', () {
      const input = NotificacionDerivacionInput(
        online: true,
        tieneDatos: false,
        syncExitosa: true,
        errorSync: false,
      );

      expect(
        NotificacionMapper.derivarEstado(input),
        NotificacionEstadoDerivado.sinDatos,
      );
    });

    test('retorna offline sin conexión', () {
      const input = NotificacionDerivacionInput(
        online: false,
        tieneDatos: true,
        syncExitosa: false,
        errorSync: false,
      );

      expect(
        NotificacionMapper.derivarEstado(input),
        NotificacionEstadoDerivado.offline,
      );
    });

    test('retorna desactualizado si sync falló', () {
      const input = NotificacionDerivacionInput(
        online: true,
        tieneDatos: true,
        syncExitosa: false,
        errorSync: false,
      );

      expect(
        NotificacionMapper.derivarEstado(input),
        NotificacionEstadoDerivado.desactualizado,
      );
    });

    test('retorna actualizado por defecto', () {
      const input = NotificacionDerivacionInput(
        online: true,
        tieneDatos: true,
        syncExitosa: true,
        errorSync: false,
      );

      expect(
        NotificacionMapper.derivarEstado(input),
        NotificacionEstadoDerivado.actualizado,
      );
    });
  });
}
