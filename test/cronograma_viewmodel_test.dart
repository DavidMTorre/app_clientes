import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:app_clientes/core/network/network_monitor.dart';
import 'package:app_clientes/features/cronograma/domain/models/cronograma_estado_derivado.dart';
import 'package:app_clientes/features/cronograma/domain/models/cronograma_resumen_model.dart';
import 'package:app_clientes/features/cronograma/domain/models/cronograma_result.dart';
import 'package:app_clientes/features/cronograma/domain/models/cuota_model.dart';
import 'package:app_clientes/features/cronograma/domain/models/pago_model.dart';
import 'package:app_clientes/features/cronograma/domain/services/cronograma_repository.dart';
import 'package:app_clientes/features/cronograma/presentation/states/cronograma_state.dart';
import 'package:app_clientes/features/cronograma/presentation/viewmodels/cronograma_viewmodel.dart';

void main() {
  CuotaModel buildCuota({String id = 'cuota-1'}) {
    return CuotaModel(
      id: id,
      creditoId: 'credito-1',
      clienteId: 'cliente-1',
      numeroCuota: 1,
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

  PagoModel buildPago({String id = 'pago-1'}) {
    return PagoModel(
      id: id,
      creditoId: 'credito-1',
      clienteId: 'cliente-1',
      cuotaId: 'cuota-1',
      montoPagado: 500,
      montoCapital: 400,
      montoInteres: 100,
      montoMora: 0,
      fechaPago: DateTime(2026, 6, 19, 10),
      estado: 'confirmado',
      createdAt: DateTime(2026, 6, 19, 10),
      updatedAt: DateTime(2026, 6, 19, 10),
    );
  }

  group('CronogramaViewModel', () {
    late _FakeCronogramaRepository repository;
    late _FakeNetworkMonitor networkMonitor;
    late CronogramaViewModel viewModel;

    setUp(() {
      repository = _FakeCronogramaRepository();
      networkMonitor = _FakeNetworkMonitor(online: true);
      viewModel = CronogramaViewModel(
        repository: repository,
        networkMonitor: networkMonitor,
      );
    });

    tearDown(() {
      viewModel.dispose();
      networkMonitor.dispose();
    });

    test('cargar() actualiza resumen, pagos y estado actualizado', () async {
      repository.resumen = CronogramaResumenModel(
        cuotas: [buildCuota()],
        estado: CronogramaEstadoDerivado.actualizado,
      );
      repository.pagos = [buildPago()];
      repository.ultimaActualizacion = DateTime.now();

      await viewModel.cargar();

      expect(viewModel.tieneCronograma, isTrue);
      expect(viewModel.tienePagos, isTrue);
      expect(viewModel.totalCuotas, 1);
      expect(viewModel.totalPagos, 1);
      expect(viewModel.state.estadoUi, CronogramaUiEstadoDerivado.actualizado);
      expect(viewModel.state.isLoading, isFalse);
    });

    test('cargar() sin datos deja estado sinDatos', () async {
      repository.resumen = const CronogramaResumenModel(
        cuotas: [],
        estado: CronogramaEstadoDerivado.sinDatos,
      );

      await viewModel.cargar();

      expect(viewModel.tieneCronograma, isFalse);
      expect(viewModel.state.estadoUi, CronogramaUiEstadoDerivado.sinDatos);
      expect(viewModel.state.resumen, isNull);
    });

    test('sincronizar() exitoso recarga datos', () async {
      repository.resumen = CronogramaResumenModel(
        cuotas: [buildCuota()],
        estado: CronogramaEstadoDerivado.actualizado,
      );
      repository.pagos = [buildPago()];
      repository.ultimaActualizacion = DateTime.now();
      repository.syncResult = CronogramaResult.success(
        mensaje: 'Cronograma sincronizado correctamente.',
      );

      await viewModel.sincronizar();

      expect(viewModel.state.estadoUi, CronogramaUiEstadoDerivado.actualizado);
      expect(viewModel.state.mensaje, 'Cronograma sincronizado correctamente.');
      expect(viewModel.state.ultimaSincronizacion, isNotNull);
    });

    test('refrescar() fuerza sincronización', () async {
      repository.resumen = CronogramaResumenModel(
        cuotas: [buildCuota()],
        estado: CronogramaEstadoDerivado.actualizado,
      );
      repository.ultimaActualizacion = DateTime.now();
      repository.syncResult = CronogramaResult.success(
        mensaje: 'Sync forzada.',
      );

      await viewModel.refrescar();

      expect(repository.syncCallCount, greaterThanOrEqualTo(1));
      expect(viewModel.state.mensaje, 'Sync forzada.');
    });

    test('sincronizar() con error remoto conserva datos actuales', () async {
      repository.resumen = CronogramaResumenModel(
        cuotas: [buildCuota(id: 'cuota-cache')],
        estado: CronogramaEstadoDerivado.actualizado,
      );
      repository.pagos = [buildPago()];
      repository.ultimaActualizacion = DateTime.now();
      await viewModel.cargar();

      repository.syncResult = CronogramaResult.failure(
        mensaje: 'Error al sincronizar cronograma.',
      );

      await viewModel.sincronizar();

      expect(viewModel.state.estadoUi, CronogramaUiEstadoDerivado.error);
      expect(viewModel.state.resumen?.cuotas.first.id, 'cuota-cache');
      expect(viewModel.state.pagos, isNotEmpty);
      expect(viewModel.state.mensaje, 'Error al sincronizar cronograma.');
    });

    test('offline sin cache deja estado sinDatos', () async {
      networkMonitor.online = false;
      repository.resumen = const CronogramaResumenModel(
        cuotas: [],
        estado: CronogramaEstadoDerivado.sinDatos,
      );

      await viewModel.cargar();

      expect(viewModel.state.estadoUi, CronogramaUiEstadoDerivado.sinDatos);
      expect(viewModel.state.online, isFalse);
      expect(viewModel.tieneCronograma, isFalse);
    });

    test('offline con cache muestra estado offline', () async {
      repository.resumen = CronogramaResumenModel(
        cuotas: [buildCuota()],
        estado: CronogramaEstadoDerivado.actualizado,
      );
      repository.ultimaActualizacion = DateTime.now();
      await viewModel.cargar();

      networkMonitor.emitConnectivity(false);
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.state.estadoUi, CronogramaUiEstadoDerivado.offline);
      expect(viewModel.estaOffline, isTrue);
      expect(viewModel.tieneCronograma, isTrue);
    });

    test('reconexión dispara sincronización con debounce', () async {
      repository.resumen = CronogramaResumenModel(
        cuotas: [buildCuota()],
        estado: CronogramaEstadoDerivado.actualizado,
      );
      repository.ultimaActualizacion = DateTime.now();
      repository.syncResult = CronogramaResult.success(
        mensaje: 'Sync reconexión.',
      );
      await viewModel.cargar();

      networkMonitor.emitConnectivity(false);
      networkMonitor.emitConnectivity(true);

      await Future<void>.delayed(const Duration(milliseconds: 600));

      expect(repository.syncCallCount, greaterThanOrEqualTo(1));
    });

    test('invalidación de estados obsoletos', () async {
      repository.cronogramaDelay = const Duration(milliseconds: 150);
      repository.resumen = CronogramaResumenModel(
        cuotas: [buildCuota(id: 'cuota-vieja')],
        estado: CronogramaEstadoDerivado.actualizado,
      );
      repository.ultimaActualizacion = DateTime.now();

      final primeraCarga = viewModel.cargar();
      viewModel.reiniciar();

      repository.resumen = CronogramaResumenModel(
        cuotas: [buildCuota(id: 'cuota-nueva')],
        estado: CronogramaEstadoDerivado.actualizado,
      );
      await viewModel.cargar();
      await primeraCarga;

      expect(viewModel.state.resumen?.cuotas.first.id, 'cuota-nueva');
    });

    test('reiniciar() restaura estado inicial', () async {
      repository.resumen = CronogramaResumenModel(
        cuotas: [buildCuota()],
        estado: CronogramaEstadoDerivado.actualizado,
      );
      repository.ultimaActualizacion = DateTime.now();
      await viewModel.cargar();

      viewModel.reiniciar();

      expect(viewModel.state, CronogramaState.initial());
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

class _FakeCronogramaRepository implements CronogramaRepository {
  CronogramaResumenModel resumen = const CronogramaResumenModel(
    cuotas: [],
    estado: CronogramaEstadoDerivado.sinDatos,
  );

  List<PagoModel> pagos = const [];
  DateTime? ultimaActualizacion;
  CronogramaResult syncResult = CronogramaResult.success(
    mensaje: 'Cronograma sincronizado correctamente.',
  );

  Duration cronogramaDelay = Duration.zero;
  int syncCallCount = 0;
  var throwOnCronograma = false;
  var throwOnPagos = false;

  @override
  Future<CronogramaResumenModel> obtenerCronograma() async {
    if (cronogramaDelay > Duration.zero) {
      await Future<void>.delayed(cronogramaDelay);
    }

    if (throwOnCronograma) {
      throw Exception('Error remoto cronograma');
    }

    return resumen;
  }

  @override
  Future<List<PagoModel>> obtenerPagos() async {
    if (throwOnPagos) {
      throw Exception('Error remoto pagos');
    }

    return pagos;
  }

  @override
  Future<CronogramaResult> sincronizarCronograma() async {
    syncCallCount++;
    return syncResult;
  }

  @override
  Future<DateTime?> obtenerUltimaActualizacion() async {
    return ultimaActualizacion;
  }
}
