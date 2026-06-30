import 'package:flutter_test/flutter_test.dart';

import 'package:app_clientes/features/cronograma/domain/models/cronograma_estado_derivado.dart';
import 'package:app_clientes/features/cronograma/domain/models/cronograma_resumen_model.dart';
import 'package:app_clientes/features/cronograma/domain/models/cronograma_result.dart';
import 'package:app_clientes/features/cronograma/domain/models/cuota_model.dart';
import 'package:app_clientes/features/cronograma/domain/models/pago_model.dart';
import 'package:app_clientes/features/cronograma/domain/services/cronograma_mapper.dart';

void main() {
  CuotaModel buildCuota({
    required String id,
    required String estado,
    required DateTime fechaVencimiento,
  }) {
    return CuotaModel(
      id: id,
      creditoId: 'credito-1',
      clienteId: 'cliente-1',
      numeroCuota: 1,
      fechaVencimiento: fechaVencimiento,
      montoCuota: 500,
      montoCapital: 400,
      montoInteres: 100,
      montoMora: 0,
      otrosCargos: 0,
      estado: estado,
      montoPagado: estado == 'pagada' ? 500 : 0,
      diasMora: 0,
      notificada: false,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    );
  }

  PagoModel buildPago({
    String? referenciaExterna,
    String estado = 'confirmado',
    String? cuotaId,
  }) {
    return PagoModel(
      id: 'pago-1',
      creditoId: 'credito-1',
      clienteId: 'cliente-1',
      cuotaId: cuotaId,
      montoPagado: 500,
      montoCapital: 400,
      montoInteres: 100,
      montoMora: 0,
      fechaPago: DateTime(2026, 6, 19, 10),
      estado: estado,
      referenciaExterna: referenciaExterna,
      createdAt: DateTime(2026, 6, 19, 10),
      updatedAt: DateTime(2026, 6, 19, 10),
    );
  }

  group('CuotaModel getters', () {
    test('estaPagada refleja estado pagada', () {
      final cuota = buildCuota(
        id: 'cuota-1',
        estado: 'pagada',
        fechaVencimiento: DateTime(2026, 6, 19),
      );

      expect(cuota.estaPagada, isTrue);
      expect(cuota.estaPendiente, isFalse);
      expect(cuota.estaVencida, isFalse);
    });

    test('estaVencida refleja estado vencida', () {
      final cuota = buildCuota(
        id: 'cuota-2',
        estado: 'vencida',
        fechaVencimiento: DateTime(2026, 5, 1),
      );

      expect(cuota.estaVencida, isTrue);
      expect(cuota.estaPagada, isFalse);
    });

    test('estaPendiente refleja estado pendiente', () {
      final cuota = buildCuota(
        id: 'cuota-3',
        estado: 'pendiente',
        fechaVencimiento: DateTime(2026, 7, 1),
      );

      expect(cuota.estaPendiente, isTrue);
      expect(cuota.estaParcial, isFalse);
    });

    test('diasRestantes calcula diferencia con fecha de vencimiento', () {
      final cuota = buildCuota(
        id: 'cuota-4',
        estado: 'pendiente',
        fechaVencimiento: DateTime(
          DateTime.now().year,
          DateTime.now().month,
          DateTime.now().day,
        ).add(const Duration(days: 5)),
      );

      expect(cuota.diasRestantes, 5);
    });
  });

  group('PagoModel getters', () {
    test('tieneReferenciaExterna cuando referencia_externa está presente', () {
      final pago = buildPago(referenciaExterna: 'REF-123');

      expect(pago.tieneReferenciaExterna, isTrue);
      expect(pago.estaConfirmado, isTrue);
    });

    test('tieneReferenciaExterna es false sin referencia', () {
      final pago = buildPago();

      expect(pago.tieneReferenciaExterna, isFalse);
    });

    test('tieneCuotaAsociada cuando cuota_id está presente', () {
      final pago = buildPago(cuotaId: 'cuota-1');

      expect(pago.tieneCuotaAsociada, isTrue);
    });

    test('estaAnulado refleja estado anulado', () {
      final pago = buildPago(estado: 'anulado');

      expect(pago.estaAnulado, isTrue);
      expect(pago.estaConfirmado, isFalse);
    });
  });

  group('CronogramaResumenModel getters', () {
    test('cuotasPagadas y cuotasPendientes', () {
      final resumen = CronogramaResumenModel(
        cuotas: [
          buildCuota(
            id: 'cuota-1',
            estado: 'pagada',
            fechaVencimiento: DateTime(2026, 4, 1),
          ),
          buildCuota(
            id: 'cuota-2',
            estado: 'pendiente',
            fechaVencimiento: DateTime(2026, 5, 1),
          ),
          buildCuota(
            id: 'cuota-3',
            estado: 'vencida',
            fechaVencimiento: DateTime(2026, 3, 1),
          ),
        ],
        estado: CronogramaEstadoDerivado.actualizado,
      );

      expect(resumen.totalCuotas, 3);
      expect(resumen.cuotasPagadas, 1);
      expect(resumen.cuotasPendientes, 2);
      expect(resumen.porcentajeAvance, closeTo(33.333, 0.001));
    });

    test('porcentajeAvance evita división por cero', () {
      const resumen = CronogramaResumenModel(
        cuotas: [],
        estado: CronogramaEstadoDerivado.sinDatos,
      );

      expect(resumen.cuotasPagadas, 0);
      expect(resumen.cuotasPendientes, 0);
      expect(resumen.porcentajeAvance, 0);
    });
  });

  group('CronogramaResult', () {
    test('success marca operación exitosa', () {
      final result = CronogramaResult.success(
        mensaje: 'Cronograma sincronizado correctamente.',
      );

      expect(result.esExitoso, isTrue);
      expect(result.success, isTrue);
      expect(result.mensaje, 'Cronograma sincronizado correctamente.');
      expect(result.estado, CronogramaEstadoDerivado.actualizado);
    });

    test('failure marca operación fallida', () {
      final result = CronogramaResult.failure(
        mensaje: 'Error al sincronizar cronograma.',
      );

      expect(result.esExitoso, isFalse);
      expect(result.success, isFalse);
      expect(result.mensaje, 'Error al sincronizar cronograma.');
      expect(result.estado, CronogramaEstadoDerivado.error);
    });
  });

  group('CronogramaEstadoDerivado extensiones', () {
    test('esValido incluye actualizado, desactualizado y offline', () {
      expect(CronogramaEstadoDerivado.actualizado.esValido, isTrue);
      expect(CronogramaEstadoDerivado.desactualizado.esValido, isTrue);
      expect(CronogramaEstadoDerivado.offline.esValido, isTrue);
      expect(CronogramaEstadoDerivado.sinDatos.esValido, isFalse);
      expect(CronogramaEstadoDerivado.error.esValido, isFalse);
    });

    test('requiereSync incluye desactualizado y offline', () {
      expect(CronogramaEstadoDerivado.desactualizado.requiereSync, isTrue);
      expect(CronogramaEstadoDerivado.offline.requiereSync, isTrue);
      expect(CronogramaEstadoDerivado.actualizado.requiereSync, isFalse);
    });
  });

  group('CronogramaMapper.derivarEstado', () {
    test('prioriza errorSync', () {
      const input = CronogramaDerivacionInput(
        online: true,
        tieneDatos: true,
        syncExitosa: true,
        errorSync: true,
      );

      expect(
        CronogramaMapper.derivarEstado(input),
        CronogramaEstadoDerivado.error,
      );
    });

    test('retorna sinDatos cuando no hay información', () {
      const input = CronogramaDerivacionInput(
        online: true,
        tieneDatos: false,
        syncExitosa: true,
        errorSync: false,
      );

      expect(
        CronogramaMapper.derivarEstado(input),
        CronogramaEstadoDerivado.sinDatos,
      );
    });

    test('retorna offline sin conexión', () {
      const input = CronogramaDerivacionInput(
        online: false,
        tieneDatos: true,
        syncExitosa: false,
        errorSync: false,
      );

      expect(
        CronogramaMapper.derivarEstado(input),
        CronogramaEstadoDerivado.offline,
      );
    });

    test('retorna desactualizado si sync falló', () {
      const input = CronogramaDerivacionInput(
        online: true,
        tieneDatos: true,
        syncExitosa: false,
        errorSync: false,
      );

      expect(
        CronogramaMapper.derivarEstado(input),
        CronogramaEstadoDerivado.desactualizado,
      );
    });

    test('retorna actualizado por defecto', () {
      const input = CronogramaDerivacionInput(
        online: true,
        tieneDatos: true,
        syncExitosa: true,
        errorSync: false,
      );

      expect(
        CronogramaMapper.derivarEstado(input),
        CronogramaEstadoDerivado.actualizado,
      );
    });
  });
}
