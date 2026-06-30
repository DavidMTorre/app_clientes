import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:app_clientes/core/network/network_monitor.dart';
import 'package:app_clientes/features/ofertas/domain/models/credito_preaprobado_model.dart';
import 'package:app_clientes/features/ofertas/domain/models/oferta_estado_derivado.dart';
import 'package:app_clientes/features/ofertas/domain/models/oferta_model.dart';
import 'package:app_clientes/features/ofertas/domain/models/oferta_result.dart';
import 'package:app_clientes/features/ofertas/domain/models/ofertas_resumen_model.dart';
import 'package:app_clientes/features/ofertas/domain/services/oferta_repository.dart';
import 'package:app_clientes/features/ofertas/presentation/states/oferta_state.dart';
import 'package:app_clientes/features/ofertas/presentation/viewmodels/oferta_viewmodel.dart';

void main() {
  OfertaModel buildOferta({String id = 'oferta-1'}) {
    return OfertaModel(
      id: id,
      tipo: 'Refinanciamiento',
      activa: true,
      gestionada: false,
      createdAt: DateTime(2026, 6, 1),
      montoOfertado: 5000,
      fechaVencimiento: DateTime(2026, 12, 31),
    );
  }

  CreditoPreaprobadoModel buildCreditoPreaprobado({String id = 'pre-1'}) {
    return CreditoPreaprobadoModel(
      id: id,
      clienteId: 'cliente-1',
      montoMaximo: 10000,
      vigenteEnRegistro: true,
      scoreConfianza: 80,
      scoreTransaccional: 75,
      segmento: 'PYME',
      createdAt: DateTime(2026, 6, 1),
      fechaVencimiento: DateTime(2026, 12, 31),
    );
  }

  OfertasResumenModel buildResumen({
    List<OfertaModel>? ofertas,
    List<CreditoPreaprobadoModel>? creditosPreaprobados,
  }) {
    return OfertasResumenModel(
      ofertas: ofertas ?? [buildOferta()],
      creditosPreaprobados: creditosPreaprobados ?? [buildCreditoPreaprobado()],
      estado: OfertaEstadoDerivado.actualizado,
    );
  }

  group('OfertaViewModel', () {
    late _FakeOfertaRepository repository;
    late _FakeNetworkMonitor networkMonitor;
    late OfertaViewModel viewModel;

    setUp(() {
      repository = _FakeOfertaRepository();
      networkMonitor = _FakeNetworkMonitor(online: true);
      viewModel = OfertaViewModel(
        repository: repository,
        networkMonitor: networkMonitor,
      );
    });

    tearDown(() {
      viewModel.dispose();
      networkMonitor.dispose();
    });

    test('cargar() éxito actualiza resumen y estado actualizado', () async {
      repository.resumen = buildResumen();
      repository.ultimaActualizacion = DateTime.now();

      await viewModel.cargar();

      expect(viewModel.tieneOfertas, isTrue);
      expect(viewModel.tieneCreditosDisponibles, isTrue);
      expect(viewModel.totalOfertas, 1);
      expect(viewModel.totalCreditosPreaprobados, 1);
      expect(viewModel.state.estadoUi, OfertaUiEstadoDerivado.actualizado);
      expect(viewModel.state.isLoading, isFalse);
      expect(viewModel.state.resumen, isNotNull);
    });

    test('sincronizar() éxito recarga datos', () async {
      repository.resumen = buildResumen();
      repository.ultimaActualizacion = DateTime.now();
      repository.syncResult = OfertaResult.success(
        mensaje: 'Ofertas sincronizadas correctamente.',
      );

      await viewModel.sincronizar();

      expect(viewModel.state.estadoUi, OfertaUiEstadoDerivado.actualizado);
      expect(
        viewModel.state.mensaje,
        'Ofertas sincronizadas correctamente.',
      );
      expect(viewModel.state.ultimaSincronizacion, isNotNull);
    });

    test('refrescar() fuerza sincronización', () async {
      repository.resumen = buildResumen();
      repository.ultimaActualizacion = DateTime.now();
      repository.syncResult = OfertaResult.success(
        mensaje: 'Sync forzada.',
      );

      await viewModel.refrescar();

      expect(repository.syncCallCount, greaterThanOrEqualTo(1));
      expect(viewModel.state.mensaje, 'Sync forzada.');
    });

    test('offline con cache muestra estado offline', () async {
      repository.resumen = buildResumen();
      repository.ultimaActualizacion = DateTime.now();
      await viewModel.cargar();

      networkMonitor.emitConnectivity(false);
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.state.estadoUi, OfertaUiEstadoDerivado.offline);
      expect(viewModel.estaOffline, isTrue);
      expect(viewModel.tieneOfertas, isTrue);
    });

    test('offline sin datos deja estado sinDatos', () async {
      networkMonitor.online = false;
      repository.resumen = const OfertasResumenModel(
        ofertas: [],
        creditosPreaprobados: [],
        estado: OfertaEstadoDerivado.sinDatos,
      );

      await viewModel.cargar();

      expect(viewModel.state.estadoUi, OfertaUiEstadoDerivado.sinDatos);
      expect(viewModel.state.online, isFalse);
      expect(viewModel.tieneOfertas, isFalse);
      expect(viewModel.state.resumen, isNull);
    });

    test('sincronizar() con error remoto conserva datos actuales', () async {
      repository.resumen = buildResumen(ofertas: [buildOferta(id: 'cache')]);
      repository.ultimaActualizacion = DateTime.now();
      await viewModel.cargar();

      repository.syncResult = OfertaResult.failure(
        mensaje: 'Error al sincronizar ofertas.',
      );

      await viewModel.sincronizar();

      expect(viewModel.state.estadoUi, OfertaUiEstadoDerivado.error);
      expect(viewModel.state.resumen?.ofertas.first.id, 'cache');
      expect(viewModel.state.mensaje, 'Error al sincronizar ofertas.');
    });

    test('reconexión dispara sincronización con debounce', () async {
      repository.resumen = buildResumen();
      repository.ultimaActualizacion = DateTime.now();
      repository.syncResult = OfertaResult.success(
        mensaje: 'Sync reconexión.',
      );
      await viewModel.cargar();

      networkMonitor.emitConnectivity(false);
      networkMonitor.emitConnectivity(true);

      await Future<void>.delayed(const Duration(milliseconds: 600));

      expect(repository.syncCallCount, greaterThanOrEqualTo(1));
    });

    test('invalidación de estados obsoletos', () async {
      repository.ofertasDelay = const Duration(milliseconds: 150);
      repository.resumen = buildResumen(ofertas: [buildOferta(id: 'vieja')]);
      repository.ultimaActualizacion = DateTime.now();

      final primeraCarga = viewModel.cargar();
      viewModel.reiniciar();

      repository.resumen = buildResumen(ofertas: [buildOferta(id: 'nueva')]);
      await viewModel.cargar();
      await primeraCarga;

      expect(viewModel.state.resumen?.ofertas.first.id, 'nueva');
    });

    test('reutilización de syncFuture evita syncs paralelas', () async {
      repository.resumen = buildResumen();
      repository.ultimaActualizacion = DateTime.now();
      repository.syncDelay = const Duration(milliseconds: 100);
      repository.syncResult = OfertaResult.success(
        mensaje: 'Sync única.',
      );

      final primeraSync = viewModel.sincronizar();
      final segundaSync = viewModel.sincronizar();

      await Future.wait([primeraSync, segundaSync]);

      expect(repository.syncCallCount, 1);
    });

    test('reiniciar() restaura estado inicial', () async {
      repository.resumen = buildResumen();
      repository.ultimaActualizacion = DateTime.now();
      await viewModel.cargar();

      viewModel.reiniciar();

      expect(viewModel.state, OfertaState.initial());
    });
  });
}

class _FakeNetworkMonitor extends NetworkMonitor {
  _FakeNetworkMonitor({this.online = true}) : super();

  bool online;
  final _controller = StreamController<bool>.broadcast();

  @override
  Future<bool> isOnline() async => online;

  @override
  Stream<bool> get onConnectivityChanged => _controller.stream;

  void emitConnectivity(bool value) {
    online = value;
    _controller.add(value);
  }

  void dispose() {
    _controller.close();
  }
}

class _FakeOfertaRepository implements OfertaRepository {
  OfertasResumenModel resumen = const OfertasResumenModel(
    ofertas: [],
    creditosPreaprobados: [],
    estado: OfertaEstadoDerivado.sinDatos,
  );

  DateTime? ultimaActualizacion;
  OfertaResult syncResult = OfertaResult.success(
    mensaje: 'Ofertas sincronizadas correctamente.',
  );

  Duration ofertasDelay = Duration.zero;
  Duration syncDelay = Duration.zero;
  int syncCallCount = 0;

  @override
  Future<OfertasResumenModel> obtenerOfertas() async {
    if (ofertasDelay > Duration.zero) {
      await Future<void>.delayed(ofertasDelay);
    }

    return resumen;
  }

  @override
  Future<OfertaResult> sincronizarOfertas() async {
    syncCallCount++;
    if (syncDelay > Duration.zero) {
      await Future<void>.delayed(syncDelay);
    }

    return syncResult;
  }

  @override
  Future<DateTime?> obtenerUltimaActualizacion() async {
    return ultimaActualizacion;
  }
}
