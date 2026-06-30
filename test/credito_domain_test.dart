import 'package:flutter_test/flutter_test.dart';

import 'package:app_clientes/features/creditos/domain/models/credito_estado_derivado.dart';
import 'package:app_clientes/features/creditos/domain/models/credito_model.dart';
import 'package:app_clientes/features/creditos/domain/models/credito_result.dart';
import 'package:app_clientes/features/creditos/domain/services/credito_mapper.dart';

void main() {
  group('CreditoModel getters', () {
    test('estaEnMora cuando diasMora > 0', () {
      const credito = CreditoModel(
        id: '1',
        numeroCredito: 'C-001',
        producto: 'Consumo',
        estado: 'vigente',
        saldoActual: 1000,
        cuotasPagadas: 5,
        cuotasTotal: 12,
        diasMora: 3,
        montoVencido: 200,
      );

      expect(credito.estaEnMora, isTrue);
    });

    test('estaEnMora es false cuando diasMora es 0', () {
      const credito = CreditoModel(
        id: '1',
        numeroCredito: 'C-001',
        producto: 'Consumo',
        estado: 'vigente',
        saldoActual: 1000,
        cuotasPagadas: 5,
        cuotasTotal: 12,
        diasMora: 0,
        montoVencido: 0,
      );

      expect(credito.estaEnMora, isFalse);
    });

    test('estaCancelado cuando saldoActual <= 0', () {
      const creditoCancelado = CreditoModel(
        id: '1',
        numeroCredito: 'C-001',
        producto: 'Consumo',
        estado: 'cancelado',
        saldoActual: 0,
        cuotasPagadas: 12,
        cuotasTotal: 12,
        diasMora: 0,
        montoVencido: 0,
      );

      expect(creditoCancelado.estaCancelado, isTrue);
    });

    test('porcentajePagado calcula cuotas pagadas sobre total', () {
      const credito = CreditoModel(
        id: '1',
        numeroCredito: 'C-001',
        producto: 'Consumo',
        estado: 'vigente',
        saldoActual: 1000,
        cuotasPagadas: 3,
        cuotasTotal: 12,
        diasMora: 0,
        montoVencido: 0,
      );

      expect(credito.porcentajePagado, 25);
    });

    test('porcentajePagado evita división por cero', () {
      const credito = CreditoModel(
        id: '1',
        numeroCredito: 'C-001',
        producto: 'Consumo',
        estado: 'vigente',
        saldoActual: 1000,
        cuotasPagadas: 3,
        cuotasTotal: 0,
        diasMora: 0,
        montoVencido: 0,
      );

      expect(credito.porcentajePagado, 0);
    });
  });

  group('CreditoResult', () {
    test('success marca operación exitosa', () {
      final result = CreditoResult.success(
        mensaje: 'Créditos sincronizados correctamente.',
      );

      expect(result.esExitoso, isTrue);
      expect(result.success, isTrue);
      expect(result.mensaje, 'Créditos sincronizados correctamente.');
      expect(result.estado, CreditoEstadoDerivado.actualizado);
    });

    test('failure marca operación fallida', () {
      final result = CreditoResult.failure(
        mensaje: 'Error al sincronizar créditos.',
      );

      expect(result.esExitoso, isFalse);
      expect(result.success, isFalse);
      expect(result.mensaje, 'Error al sincronizar créditos.');
      expect(result.estado, CreditoEstadoDerivado.error);
    });
  });

  group('CreditoMapper.derivarEstado', () {
    test('prioriza errorSync', () {
      const input = CreditoDerivacionInput(
        online: true,
        tieneDatos: true,
        syncExitosa: true,
        errorSync: true,
      );

      expect(
        CreditoMapper.derivarEstado(input),
        CreditoEstadoDerivado.error,
      );
    });

    test('retorna sinDatos cuando no hay información', () {
      const input = CreditoDerivacionInput(
        online: true,
        tieneDatos: false,
        syncExitosa: true,
        errorSync: false,
      );

      expect(
        CreditoMapper.derivarEstado(input),
        CreditoEstadoDerivado.sinDatos,
      );
    });

    test('retorna offline sin conexión', () {
      const input = CreditoDerivacionInput(
        online: false,
        tieneDatos: true,
        syncExitosa: false,
        errorSync: false,
      );

      expect(
        CreditoMapper.derivarEstado(input),
        CreditoEstadoDerivado.offline,
      );
    });

    test('retorna desactualizado si sync falló', () {
      const input = CreditoDerivacionInput(
        online: true,
        tieneDatos: true,
        syncExitosa: false,
        errorSync: false,
      );

      expect(
        CreditoMapper.derivarEstado(input),
        CreditoEstadoDerivado.desactualizado,
      );
    });

    test('retorna actualizado por defecto', () {
      const input = CreditoDerivacionInput(
        online: true,
        tieneDatos: true,
        syncExitosa: true,
        errorSync: false,
      );

      expect(
        CreditoMapper.derivarEstado(input),
        CreditoEstadoDerivado.actualizado,
      );
    });
  });
}
