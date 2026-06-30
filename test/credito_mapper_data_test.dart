import 'package:flutter_test/flutter_test.dart';

import 'package:app_clientes/features/creditos/data/models/credito_mapper_data.dart';
import 'package:app_clientes/features/creditos/domain/models/credito_detalle_model.dart';
import 'package:app_clientes/features/creditos/domain/models/credito_model.dart';

void main() {
  group('CreditoMapperData', () {
    final sampleMap = {
      'id': 'credito-1',
      'cliente_id': 'cliente-1',
      'numero_credito': 'C-100',
      'producto': 'Consumo',
      'monto_desembolsado': 10000,
      'plazo_meses': 24,
      'tea': 18.5,
      'tipo_cuota': 'mensual',
      'garantia': 'sin_garantia',
      'estado': 'vigente',
      'fecha_desembolso': '2025-01-15',
      'fecha_vencimiento': '2026-12-31',
      'saldo_actual': 2500.50,
      'cuotas_total': 24,
      'cuotas_pagadas': 6,
      'dias_mora': 0,
      'monto_vencido': 0,
    };

    test('toCreditoModel mapea campos de creditos', () {
      final credito = CreditoMapperData.toCreditoModel(sampleMap);

      expect(credito, isA<CreditoModel>());
      expect(credito.id, 'credito-1');
      expect(credito.numeroCredito, 'C-100');
      expect(credito.producto, 'Consumo');
      expect(credito.saldoActual, 2500.50);
      expect(credito.cuotasPagadas, 6);
      expect(credito.cuotasTotal, 24);
      expect(credito.porcentajePagado, 25);
      expect(credito.fechaVencimiento, DateTime(2026, 12, 31));
    });

    test('toCreditoDetalleModel mapea campos completos', () {
      final detalle = CreditoMapperData.toCreditoDetalleModel(sampleMap);

      expect(detalle, isA<CreditoDetalleModel>());
      expect(detalle.montoDesembolsado, 10000);
      expect(detalle.plazoMeses, 24);
      expect(detalle.tea, 18.5);
      expect(detalle.tipoCuota, 'mensual');
      expect(detalle.garantia, 'sin_garantia');
      expect(detalle.fechaDesembolso, DateTime(2025, 1, 15));
      expect(detalle.fechaVencimiento, DateTime(2026, 12, 31));
    });

    test('maneja valores null con defaults seguros', () {
      final credito = CreditoMapperData.toCreditoModel({
        'id': 'credito-2',
        'numero_credito': null,
        'producto': null,
        'estado': null,
        'saldo_actual': null,
        'cuotas_pagadas': null,
        'cuotas_total': null,
        'dias_mora': null,
        'monto_vencido': null,
        'fecha_vencimiento': null,
      });

      expect(credito.numeroCredito, '');
      expect(credito.producto, '');
      expect(credito.estado, 'vigente');
      expect(credito.saldoActual, 0);
      expect(credito.cuotasPagadas, 0);
      expect(credito.cuotasTotal, 0);
      expect(credito.diasMora, 0);
      expect(credito.montoVencido, 0);
      expect(credito.fechaVencimiento, isNull);
    });

    test('fromJson y encodeCreditos conservan el cache serializado', () {
      final payload = CreditoMapperData.encodeCreditos([sampleMap]);
      final decoded = CreditoMapperData.decodeCreditos(payload);

      expect(decoded.length, 1);
      expect(decoded.first['id'], 'credito-1');
      expect(decoded.first['numero_credito'], 'C-100');
      expect(decoded.first['saldo_actual'], 2500.50);
    });

    test('buscarDetalleEnCache encuentra crédito por id', () {
      final detalle = CreditoMapperData.buscarDetalleEnCache(
        [sampleMap],
        'credito-1',
      );

      expect(detalle, isNotNull);
      expect(detalle!.id, 'credito-1');
      expect(detalle.montoDesembolsado, 10000);
    });

    test('parsea montos numéricos como string', () {
      final credito = CreditoMapperData.toCreditoModel({
        'id': 'credito-3',
        'saldo_actual': '1500.75',
        'cuotas_pagadas': '3',
        'cuotas_total': '12',
        'dias_mora': '2',
        'monto_vencido': '100.25',
      });

      expect(credito.saldoActual, 1500.75);
      expect(credito.cuotasPagadas, 3);
      expect(credito.cuotasTotal, 12);
      expect(credito.diasMora, 2);
      expect(credito.montoVencido, 100.25);
      expect(credito.estaEnMora, isTrue);
    });
  });
}
