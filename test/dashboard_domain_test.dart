import 'package:flutter_test/flutter_test.dart';

import 'package:app_clientes/features/dashboard/domain/models/dashboard_alerta_model.dart';
import 'package:app_clientes/features/dashboard/domain/models/dashboard_campana_model.dart';
import 'package:app_clientes/features/dashboard/domain/models/dashboard_credito_model.dart';
import 'package:app_clientes/features/dashboard/domain/models/dashboard_estado_derivado.dart';
import 'package:app_clientes/features/dashboard/domain/models/dashboard_resumen_model.dart';
import 'package:app_clientes/features/dashboard/domain/services/dashboard_mapper.dart';

void main() {
  group('Dashboard domain getters', () {
    test('DashboardCreditoModel.estaEnMora', () {
      const credito = DashboardCreditoModel(
        id: '1',
        numeroCredito: 'C-001',
        producto: 'Consumo',
        estado: 'vigente',
        saldoActual: 1000,
        montoDesembolsado: 5000,
        diasMora: 3,
        montoVencido: 200,
      );

      expect(credito.estaEnMora, isTrue);
      expect(credito.tieneDeudaPendiente, isTrue);
    });

    test('DashboardCampanaModel.vigente', () {
      final campana = DashboardCampanaModel(
        id: '1',
        tipo: 'Refinanciamiento',
        montoOfertado: 15000,
        fechaVencimiento: DateTime.now().add(const Duration(days: 5)),
        activa: true,
        gestionada: false,
      );

      expect(campana.vigente, isTrue);
    });

    test('DashboardAlertaModel.requiereAtencion', () {
      final alerta = DashboardAlertaModel(
        id: '1',
        tipoAlerta: 'MORA',
        mensaje: 'Crédito en mora',
        leida: false,
        fechaCreacion: DateTime(2026, 1, 15),
      );

      expect(alerta.requiereAtencion, isTrue);
    });
  });

  group('DashboardResumenModel', () {
    test('creditosEnMora cuenta créditos en mora', () {
      const resumen = DashboardResumenModel(
        cliente: null,
        creditos: [
          DashboardCreditoModel(
            id: '1',
            numeroCredito: 'C-001',
            producto: 'Consumo',
            estado: 'vigente',
            saldoActual: 1000,
            montoDesembolsado: 5000,
            diasMora: 2,
            montoVencido: 100,
          ),
          DashboardCreditoModel(
            id: '2',
            numeroCredito: 'C-002',
            producto: 'Comercial',
            estado: 'vigente',
            saldoActual: 500,
            montoDesembolsado: 3000,
            diasMora: 0,
            montoVencido: 0,
          ),
        ],
        campanas: [],
        alertas: [],
        estado: DashboardEstadoDerivado.actualizado,
      );

      expect(resumen.creditosEnMora, 1);
      expect(resumen.tieneDatos, isTrue);
    });
  });

  group('DashboardMapper.calcularDesactualizacion', () {
    test('marca desactualizado cuando cache expiró', () {
      final ultimaActualizacion = DateTime(2026, 6, 17, 10);
      final now = DateTime(2026, 6, 19, 12);

      expect(
        DashboardMapper.calcularDesactualizacion(
          DashboardDesactualizacionInput(
            tieneDatos: true,
            online: true,
            syncExitosa: true,
            errorSync: false,
            ultimaActualizacion: ultimaActualizacion,
            now: now,
          ),
        ),
        DashboardEstadoDerivado.desactualizado,
      );
    });

    test('marca actualizado con cache vigente', () {
      final ultimaActualizacion = DateTime(2026, 6, 19, 10);
      final now = DateTime(2026, 6, 19, 12);

      expect(
        DashboardMapper.calcularDesactualizacion(
          DashboardDesactualizacionInput(
            tieneDatos: true,
            online: true,
            syncExitosa: true,
            errorSync: false,
            ultimaActualizacion: ultimaActualizacion,
            now: now,
          ),
        ),
        DashboardEstadoDerivado.actualizado,
      );
    });
  });

  group('DashboardMapper.derivarEstado', () {
    test('prioriza errorSync', () {
      const input = DashboardDerivacionInput(
        tieneDatos: true,
        online: true,
        syncExitosa: true,
        errorSync: true,
      );

      expect(
        DashboardMapper.derivarEstado(input),
        DashboardEstadoDerivado.error,
      );
    });

    test('retorna sinDatos cuando no hay información', () {
      const input = DashboardDerivacionInput(
        tieneDatos: false,
        online: true,
        syncExitosa: true,
        errorSync: false,
      );

      expect(
        DashboardMapper.derivarEstado(input),
        DashboardEstadoDerivado.sinDatos,
      );
    });

    test('retorna offline sin conexión', () {
      const input = DashboardDerivacionInput(
        tieneDatos: true,
        online: false,
        syncExitosa: false,
        errorSync: false,
      );

      expect(
        DashboardMapper.derivarEstado(input),
        DashboardEstadoDerivado.offline,
      );
    });

    test('retorna desactualizado si sync falló', () {
      const input = DashboardDerivacionInput(
        tieneDatos: true,
        online: true,
        syncExitosa: false,
        errorSync: false,
      );

      expect(
        DashboardMapper.derivarEstado(input),
        DashboardEstadoDerivado.desactualizado,
      );
    });

    test('retorna actualizado por defecto', () {
      const input = DashboardDerivacionInput(
        tieneDatos: true,
        online: true,
        syncExitosa: true,
        errorSync: false,
      );

      expect(
        DashboardMapper.derivarEstado(input),
        DashboardEstadoDerivado.actualizado,
      );
    });
  });
}
