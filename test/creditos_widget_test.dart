import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:app_clientes/app/theme/app_theme.dart';
import 'package:app_clientes/core/network/network_monitor.dart';
import 'package:app_clientes/features/creditos/domain/models/credito_detalle_model.dart';
import 'package:app_clientes/features/creditos/domain/models/credito_estado_derivado.dart';
import 'package:app_clientes/features/creditos/domain/models/credito_model.dart';
import 'package:app_clientes/features/creditos/domain/models/credito_result.dart';
import 'package:app_clientes/features/creditos/domain/services/credito_repository.dart';
import 'package:app_clientes/features/creditos/presentation/screens/creditos_screen.dart';
import 'package:app_clientes/features/creditos/presentation/states/credito_state.dart';
import 'package:app_clientes/features/creditos/presentation/viewmodels/credito_viewmodel.dart';
import 'package:app_clientes/features/creditos/presentation/widgets/credito_card.dart';

void main() {
  const sampleCredito = CreditoModel(
    id: 'credito-1',
    numeroCredito: 'C-100',
    producto: 'Consumo',
    estado: 'vigente',
    saldoActual: 2500,
    cuotasPagadas: 6,
    cuotasTotal: 12,
    diasMora: 0,
    montoVencido: 0,
  );

  group('Creditos UI', () {
    testWidgets('CreditosScreen renderiza', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            creditoViewModelProvider.overrideWith(
              (ref) => _FakeCreditoViewModel(
                CreditoState.initial().copyWith(
                  creditos: const [sampleCredito],
                  estadoUi: CreditoUiEstadoDerivado.actualizado,
                  estadoDominio: CreditoEstadoDerivado.actualizado,
                ),
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const CreditosScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Créditos'), findsOneWidget);
      expect(find.text('Mis créditos'), findsOneWidget);
      expect(find.text('C-100'), findsOneWidget);
    });

    testWidgets('estado sinDatos renderiza mensaje vacío', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            creditoViewModelProvider.overrideWith(
              (ref) => _FakeCreditoViewModel(
                CreditoState.initial().copyWith(
                  estadoUi: CreditoUiEstadoDerivado.sinDatos,
                  estadoDominio: CreditoEstadoDerivado.sinDatos,
                ),
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const CreditosScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(
        find.text('Aún no tienes créditos registrados.'),
        findsOneWidget,
      );
    });

    testWidgets('CreditoCard renderiza número de crédito', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: CreditoCard(credito: sampleCredito),
          ),
        ),
      );

      expect(find.text('C-100'), findsOneWidget);
      expect(find.text('Consumo'), findsOneWidget);
    });

    testWidgets('tap en CreditoCard navega al detalle', (WidgetTester tester) async {
      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => Scaffold(
              body: CreditoCard(credito: sampleCredito),
            ),
          ),
          GoRoute(
            path: '/creditos/:id',
            builder: (context, state) => Scaffold(
              body: Text('Detalle ${state.pathParameters['id']}'),
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light,
          routerConfig: router,
        ),
      );

      await tester.pumpAndSettle();
      await tester.tap(find.text('C-100'));
      await tester.pumpAndSettle();

      expect(find.text('Detalle credito-1'), findsOneWidget);
    });
  });
}

class _FakeCreditoViewModel extends CreditoViewModel {
  _FakeCreditoViewModel(CreditoState initialState)
      : super(
          repository: _MockCreditoRepository(),
          networkMonitor: NetworkMonitor(),
        ) {
    state = initialState;
  }

  @override
  Future<void> cargar() async {}
}

class _MockCreditoRepository implements CreditoRepository {
  @override
  Future<CreditoDetalleModel?> obtenerDetalleCredito(String creditoId) async =>
      null;

  @override
  Future<List<CreditoModel>> obtenerCreditos() async => const [];

  @override
  Future<DateTime?> obtenerUltimaActualizacion() async => null;

  @override
  Future<CreditoResult> sincronizarCreditos() async {
    return CreditoResult.success(mensaje: 'Mock sync');
  }
}
