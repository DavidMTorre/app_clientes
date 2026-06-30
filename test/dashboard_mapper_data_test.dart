import 'package:flutter_test/flutter_test.dart';

import 'package:app_clientes/features/dashboard/data/models/dashboard_mapper_data.dart';
import 'package:app_clientes/features/dashboard/domain/models/dashboard_alerta_model.dart';
import 'package:app_clientes/features/dashboard/domain/models/dashboard_campana_model.dart';
import 'package:app_clientes/features/dashboard/domain/models/dashboard_cliente_model.dart';
import 'package:app_clientes/features/dashboard/domain/models/dashboard_credito_model.dart';
import 'package:app_clientes/features/dashboard/domain/models/dashboard_estado_derivado.dart';
import 'package:app_clientes/features/dashboard/domain/models/dashboard_resumen_model.dart';

void main() {
  group('DashboardMapperData', () {
    test('toDashboardResumen soporta cliente sin créditos, campañas ni alertas', () {
      const cliente = DashboardClienteModel(
        id: 'cliente-1',
        nombres: 'Juan',
        apellidos: 'Pérez',
        numeroDocumento: '12345678',
        estado: 'activo',
      );

      final resumen = DashboardMapperData.toDashboardResumen(
        cliente: cliente,
        creditos: const [],
        campanas: const [],
        alertas: const [],
        estado: DashboardEstadoDerivado.actualizado,
      );

      expect(resumen.creditos, isEmpty);
      expect(resumen.campanas, isEmpty);
      expect(resumen.alertas, isEmpty);
      expect(resumen.tieneDatos, isTrue);
    });

    test('fromJson y toJson conservan el dashboard serializado', () {
      final original = DashboardResumenModel(
        cliente: const DashboardClienteModel(
          id: 'cliente-1',
          nombres: 'Ana',
          apellidos: 'García',
          numeroDocumento: '87654321',
          telefono: '999888777',
          email: 'ana@example.com',
          estado: 'activo',
        ),
        creditos: const [
          DashboardCreditoModel(
            id: 'credito-1',
            numeroCredito: 'C-001',
            producto: 'Consumo',
            estado: 'vigente',
            saldoActual: 1500,
            montoDesembolsado: 5000,
            diasMora: 0,
            montoVencido: 0,
          ),
        ],
        campanas: [
          DashboardCampanaModel(
            id: 'campana-1',
            tipo: 'Refinanciamiento',
            montoOfertado: 10000,
            fechaVencimiento: DateTime(2026, 12, 31),
            activa: true,
            gestionada: false,
          ),
        ],
        alertas: [
          DashboardAlertaModel(
            id: 'alerta-1',
            tipoAlerta: 'MORA',
            mensaje: 'Crédito en mora',
            leida: false,
            fechaCreacion: DateTime(2026, 6, 1, 10, 30),
          ),
        ],
        estado: DashboardEstadoDerivado.actualizado,
        ultimaActualizacion: DateTime(2026, 6, 19, 12),
      );

      final decoded = DashboardMapperData.fromJson(
        DashboardMapperData.toJson(original),
      );

      expect(decoded, original);
    });

    test('toCreditoModel mapea campos de creditos', () {
      final credito = DashboardMapperData.toCreditoModel({
        'id': 'credito-1',
        'numero_credito': 'C-100',
        'producto': 'Comercial',
        'estado': 'vigente',
        'saldo_actual': 2500.50,
        'monto_desembolsado': 10000,
        'dias_mora': 5,
        'monto_vencido': 300,
        'fecha_vencimiento': '2026-12-31',
      });

      expect(credito.estaEnMora, isTrue);
      expect(credito.numeroCredito, 'C-100');
    });
  });
}
