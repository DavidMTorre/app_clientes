import 'package:flutter_test/flutter_test.dart';

import 'package:app_clientes/features/cronograma/data/models/cronograma_mapper_data.dart';
import 'package:app_clientes/features/cronograma/domain/models/cuota_model.dart';
import 'package:app_clientes/features/cronograma/domain/models/pago_model.dart';

void main() {
  group('CronogramaMapperData', () {
    final sampleCuotaMap = {
      'id': 'cuota-1',
      'credito_id': 'credito-1',
      'cliente_id': 'cliente-1',
      'numero_cuota': 1,
      'fecha_vencimiento': '2026-07-15',
      'monto_cuota': 500.50,
      'monto_capital': 400.25,
      'monto_interes': 100.25,
      'monto_mora': 0,
      'otros_cargos': 15.00,
      'saldo_capital': 9600.00,
      'estado': 'pendiente',
      'monto_pagado': 0,
      'fecha_pago': null,
      'dias_mora': 0,
      'notificada': false,
      'fecha_ultima_notificacion': null,
      'created_at': '2026-01-01T08:00:00.000',
      'updated_at': '2026-06-19T10:00:00.000',
    };

    final samplePagoMap = {
      'id': 'pago-1',
      'credito_id': 'credito-1',
      'cliente_id': 'cliente-1',
      'cuota_id': 'cuota-1',
      'numero_cuota': 1,
      'monto_pagado': 500.50,
      'monto_capital': 400.25,
      'monto_interes': 100.25,
      'monto_mora': 0,
      'fecha_pago': '2026-06-19T14:30:00.000',
      'medio_pago': 'transferencia',
      'canal': 'app',
      'referencia_externa': 'REF-12345',
      'estado': 'confirmado',
      'observaciones': 'Pago registrado',
      'created_at': '2026-06-19T14:30:00.000',
      'updated_at': '2026-06-19T14:30:00.000',
    };

    test('toCuotaModel mapea campos de cronograma_cuotas', () {
      final cuota = CronogramaMapperData.toCuotaModel(sampleCuotaMap);

      expect(cuota, isA<CuotaModel>());
      expect(cuota.id, 'cuota-1');
      expect(cuota.creditoId, 'credito-1');
      expect(cuota.clienteId, 'cliente-1');
      expect(cuota.numeroCuota, 1);
      expect(cuota.fechaVencimiento, DateTime(2026, 7, 15));
      expect(cuota.montoCuota, 500.50);
      expect(cuota.montoCapital, 400.25);
      expect(cuota.montoInteres, 100.25);
      expect(cuota.otrosCargos, 15.00);
      expect(cuota.saldoCapital, 9600.00);
      expect(cuota.estado, 'pendiente');
      expect(cuota.estaPendiente, isTrue);
      expect(cuota.notificada, isFalse);
    });

    test('toPagoModel mapea campos de pagos', () {
      final pago = CronogramaMapperData.toPagoModel(samplePagoMap);

      expect(pago, isA<PagoModel>());
      expect(pago.id, 'pago-1');
      expect(pago.cuotaId, 'cuota-1');
      expect(pago.numeroCuota, 1);
      expect(pago.montoPagado, 500.50);
      expect(pago.medioPago, 'transferencia');
      expect(pago.canal, 'app');
      expect(pago.referenciaExterna, 'REF-12345');
      expect(pago.tieneReferenciaExterna, isTrue);
      expect(pago.estaConfirmado, isTrue);
      expect(pago.tieneCuotaAsociada, isTrue);
    });

    test('maneja valores null con defaults seguros en cuota', () {
      final cuota = CronogramaMapperData.toCuotaModel({
        'id': 'cuota-2',
        'credito_id': 'credito-1',
        'cliente_id': 'cliente-1',
        'numero_cuota': null,
        'fecha_vencimiento': null,
        'monto_cuota': null,
        'monto_capital': null,
        'monto_interes': null,
        'monto_mora': null,
        'otros_cargos': null,
        'saldo_capital': null,
        'estado': null,
        'monto_pagado': null,
        'fecha_pago': null,
        'dias_mora': null,
        'notificada': null,
        'fecha_ultima_notificacion': null,
        'created_at': null,
        'updated_at': null,
      });

      expect(cuota.numeroCuota, 0);
      expect(cuota.montoCuota, 0);
      expect(cuota.estado, 'pendiente');
      expect(cuota.saldoCapital, isNull);
      expect(cuota.fechaPago, isNull);
      expect(cuota.fechaUltimaNotificacion, isNull);
    });

    test('maneja valores null en pago sin cuota asociada', () {
      final pago = CronogramaMapperData.toPagoModel({
        'id': 'pago-2',
        'credito_id': 'credito-1',
        'cliente_id': 'cliente-1',
        'cuota_id': null,
        'numero_cuota': null,
        'monto_pagado': 200,
        'monto_capital': null,
        'monto_interes': null,
        'monto_mora': null,
        'fecha_pago': null,
        'medio_pago': null,
        'canal': null,
        'referencia_externa': null,
        'estado': null,
        'observaciones': null,
        'created_at': null,
        'updated_at': null,
      });

      expect(pago.cuotaId, isNull);
      expect(pago.numeroCuota, isNull);
      expect(pago.tieneCuotaAsociada, isFalse);
      expect(pago.tieneReferenciaExterna, isFalse);
      expect(pago.estado, 'confirmado');
      expect(pago.montoCapital, 0);
    });

    test('encodeCuotas y decodeCuotas conservan el cache serializado', () {
      final payload = CronogramaMapperData.encodeCuotas([sampleCuotaMap]);
      final decoded = CronogramaMapperData.decodeCuotas(payload);

      expect(decoded.length, 1);
      expect(decoded.first['id'], 'cuota-1');
      expect(decoded.first['numero_cuota'], 1);
      expect(decoded.first['monto_cuota'], 500.50);
    });

    test('encodePagos y decodePagos conservan el cache serializado', () {
      final payload = CronogramaMapperData.encodePagos([samplePagoMap]);
      final decoded = CronogramaMapperData.decodePagos(payload);

      expect(decoded.length, 1);
      expect(decoded.first['id'], 'pago-1');
      expect(decoded.first['referencia_externa'], 'REF-12345');
      expect(decoded.first['monto_pagado'], 500.50);
    });

    test('parsea montos numéricos como string', () {
      final cuota = CronogramaMapperData.toCuotaModel({
        'id': 'cuota-3',
        'credito_id': 'credito-1',
        'cliente_id': 'cliente-1',
        'numero_cuota': '2',
        'fecha_vencimiento': '2026-08-15',
        'monto_cuota': '600.75',
        'monto_capital': '500.50',
        'monto_interes': '100.25',
        'monto_mora': '0',
        'otros_cargos': '0',
        'estado': 'pagada',
        'monto_pagado': '600.75',
        'dias_mora': '0',
        'notificada': 'true',
        'created_at': '2026-01-01T08:00:00.000',
        'updated_at': '2026-06-19T10:00:00.000',
      });

      expect(cuota.numeroCuota, 2);
      expect(cuota.montoCuota, 600.75);
      expect(cuota.estaPagada, isTrue);
      expect(cuota.notificada, isTrue);
    });

    test('parsea fechas en pagos correctamente', () {
      final pago = CronogramaMapperData.toPagoModel({
        'id': 'pago-3',
        'credito_id': 'credito-1',
        'cliente_id': 'cliente-1',
        'monto_pagado': 100,
        'monto_capital': 0,
        'monto_interes': 0,
        'monto_mora': 0,
        'fecha_pago': '2026-03-10T09:15:00.000',
        'estado': 'anulado',
        'created_at': '2026-03-10T09:15:00.000',
        'updated_at': '2026-03-10T09:15:00.000',
      });

      expect(pago.fechaPago, DateTime.parse('2026-03-10T09:15:00.000'));
      expect(pago.estaAnulado, isTrue);
    });
  });
}
