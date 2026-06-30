import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:app_clientes/app/theme/app_theme.dart';
import 'package:app_clientes/core/network/network_monitor.dart';
import 'package:app_clientes/features/cronograma/domain/models/cronograma_estado_derivado.dart';
import 'package:app_clientes/features/cronograma/domain/models/cronograma_resumen_model.dart';
import 'package:app_clientes/features/cronograma/domain/models/cronograma_result.dart';
import 'package:app_clientes/features/cronograma/domain/models/cuota_model.dart';
import 'package:app_clientes/features/cronograma/domain/models/pago_model.dart';
import 'package:app_clientes/features/cronograma/domain/services/cronograma_repository.dart';
import 'package:app_clientes/features/cronograma/presentation/screens/cronograma_screen.dart';
import 'package:app_clientes/features/cronograma/presentation/screens/historial_pagos_screen.dart';
import 'package:app_clientes/features/cronograma/presentation/states/cronograma_state.dart';
import 'package:app_clientes/features/cronograma/presentation/viewmodels/cronograma_viewmodel.dart';
import 'package:app_clientes/features/cronograma/presentation/widgets/cronograma_empty_state.dart';
import 'package:app_clientes/features/cronograma/presentation/widgets/cronograma_loading_view.dart';
import 'package:app_clientes/features/cronograma/presentation/widgets/cuota_card.dart';
import 'package:app_clientes/features/cronograma/presentation/widgets/pago_card.dart';

void main() {
  CuotaModel buildCuota() {
    return CuotaModel(
      id: 'cuota-1',
      creditoId: 'credito-1',
      clienteId: 'cliente-1',
      numeroCuota: 3,
      fechaVencimiento: DateTime(2026, 7, 15),
      montoCuota: 500,
      montoCapital: 400,
      montoInteres: 100,
      montoMora: 0,
      otrosCargos: 0,
      estado: 'pendiente',
      montoPagado: 0,
      diasMora: 0,
      notificada: false,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 6, 19),
    );
  }

  PagoModel buildPago() {
    return PagoModel(
      id: 'pago-1',
      creditoId: 'credito-1',
      clienteId: 'cliente-1',
      cuotaId: 'cuota-1',
      montoPagado: 500,
      montoCapital: 400,
      montoInteres: 100,
      montoMora: 0,
      fechaPago: DateTime(2026, 6, 19, 10),
      estado: 'confirmado',
      canal: 'App',
      medioPago: 'Transferencia',
      referenciaExterna: 'REF-001',
      createdAt: DateTime(2026, 6, 19, 10),
      updatedAt: DateTime(2026, 6, 19, 10),
    );
  }

  group('Cronograma UI', () {
    testWidgets('CronogramaLoadingView renderiza', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: CronogramaLoadingView()),
        ),
      );

      expect(find.byType(CronogramaLoadingView), findsOneWidget);
    });

    testWidgets('CronogramaEmptyState renderiza', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: CronogramaEmptyState(
              tipo: CronogramaEmptyTipo.sinCuotas,
            ),
          ),
        ),
      );

      expect(
        find.text('Aún no tienes cuotas registradas en tu cronograma.'),
        findsOneWidget,
      );
    });

    testWidgets('CuotaCard renderiza correctamente', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(body: CuotaCard(cuota: buildCuota())),
        ),
      );

      expect(find.text('Cuota 3'), findsOneWidget);
      expect(find.text('PENDIENTE'), findsOneWidget);
      expect(find.textContaining('S/ 500.00'), findsOneWidget);
    });

    testWidgets('PagoCard renderiza correctamente', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(body: PagoCard(pago: buildPago())),
        ),
      );

      expect(find.text('CONFIRMADO'), findsOneWidget);
      expect(find.text('App'), findsOneWidget);
      expect(find.text('Transferencia'), findsOneWidget);
      expect(find.text('REF-001'), findsOneWidget);
    });

    testWidgets('navegación a historial de pagos', (WidgetTester tester) async {
      final sharedState = CronogramaState.initial().copyWith(
        resumen: CronogramaResumenModel(
          cuotas: [buildCuota()],
          estado: CronogramaEstadoDerivado.actualizado,
        ),
        pagos: [buildPago()],
        estadoUi: CronogramaUiEstadoDerivado.actualizado,
        estadoDominio: CronogramaEstadoDerivado.actualizado,
      );
      final fakeViewModel = _FakeCronogramaViewModel(sharedState);

      final router = GoRouter(
        initialLocation: '/cronograma',
        routes: [
          GoRoute(
            path: '/cronograma',
            builder: (context, state) => const CronogramaScreen(),
            routes: [
              GoRoute(
                path: 'pagos',
                builder: (context, state) => const HistorialPagosScreen(),
              ),
            ],
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            cronogramaViewModelProvider.overrideWith((ref) => fakeViewModel),
          ],
          child: MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Cuota 3'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Ver historial de pagos'),
        120,
      );
      await tester.pumpAndSettle();

      expect(find.text('Ver historial de pagos'), findsOneWidget);
      await tester.tap(find.text('Ver historial de pagos'));
      await tester.pumpAndSettle();

      expect(find.text('Historial de pagos'), findsOneWidget);
      expect(find.text('CONFIRMADO'), findsOneWidget);
    });
  });
}

class _FakeCronogramaViewModel extends CronogramaViewModel {
  _FakeCronogramaViewModel(CronogramaState initialState)
      : super(
          repository: _MockCronogramaRepository(),
          networkMonitor: _SilentNetworkMonitor(),
        ) {
    state = initialState;
  }

  @override
  Future<void> cargar() async {}
}

class _SilentNetworkMonitor extends NetworkMonitor {
  _SilentNetworkMonitor() : super(connectivity: Connectivity());

  @override
  Stream<bool> get onConnectivityChanged => const Stream<bool>.empty();

  @override
  Future<bool> isOnline() async => true;
}

class _MockCronogramaRepository implements CronogramaRepository {
  @override
  Future<CronogramaResumenModel> obtenerCronograma() async {
    return const CronogramaResumenModel(
      cuotas: [],
      estado: CronogramaEstadoDerivado.sinDatos,
    );
  }

  @override
  Future<List<PagoModel>> obtenerPagos() async => const [];

  @override
  Future<DateTime?> obtenerUltimaActualizacion() async => null;

  @override
  Future<CronogramaResult> sincronizarCronograma() async {
    return CronogramaResult.success(mensaje: 'Mock sync');
  }
}
