import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:app_clientes/core/network/network_monitor.dart';
import 'package:app_clientes/features/perfil/domain/models/dispositivo_cliente_model.dart';
import 'package:app_clientes/features/perfil/domain/models/perfil_cliente_model.dart';
import 'package:app_clientes/features/perfil/domain/models/perfil_estado_derivado.dart';
import 'package:app_clientes/features/perfil/domain/models/perfil_result.dart';
import 'package:app_clientes/features/perfil/domain/models/perfil_resumen_model.dart';
import 'package:app_clientes/features/perfil/domain/services/perfil_repository.dart';
import 'package:app_clientes/features/perfil/presentation/states/perfil_state.dart';
import 'package:app_clientes/features/perfil/presentation/viewmodels/perfil_viewmodel.dart';

void main() {
  PerfilClienteModel buildPerfil({String id = 'cliente-1'}) {
    return PerfilClienteModel(
      id: id,
      nombres: 'Juan',
      apellidos: 'Pérez',
      tipoDocumento: 'DNI',
      numeroDocumento: '12345678',
      estado: 'activo',
      enListaNegra: false,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 6, 1),
      telefono: '999888777',
      email: 'juan@example.com',
    );
  }

  DispositivoClienteModel buildDispositivo({String id = 'dispositivo-1'}) {
    return DispositivoClienteModel(
      id: id,
      clienteId: 'cliente-1',
      tokenFcm: 'token-fcm',
      plataforma: 'android',
      activo: true,
      createdAt: DateTime(2026, 6, 1),
    );
  }

  PerfilResumenModel buildResumen({
    PerfilClienteModel? perfil,
    List<DispositivoClienteModel>? dispositivos,
  }) {
    return PerfilResumenModel(
      perfil: perfil ?? buildPerfil(),
      dispositivos: dispositivos ?? [buildDispositivo()],
      estado: PerfilEstadoDerivado.actualizado,
    );
  }

  group('PerfilViewModel', () {
    late _FakePerfilRepository repository;
    late _FakeNetworkMonitor networkMonitor;
    late PerfilViewModel viewModel;

    setUp(() {
      repository = _FakePerfilRepository();
      networkMonitor = _FakeNetworkMonitor(online: true);
      viewModel = PerfilViewModel(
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

      expect(viewModel.tienePerfil, isTrue);
      expect(viewModel.tieneDispositivos, isTrue);
      expect(viewModel.cantidadDispositivos, 1);
      expect(viewModel.perfil?.id, 'cliente-1');
      expect(viewModel.dispositivos.length, 1);
      expect(viewModel.state.estadoUi, PerfilUiEstadoDerivado.actualizado);
      expect(viewModel.state.isLoading, isFalse);
      expect(viewModel.state.resumen, isNotNull);
    });

    test('sincronizar() éxito recarga datos', () async {
      repository.resumen = buildResumen();
      repository.ultimaActualizacion = DateTime.now();
      repository.syncResult = PerfilResult.success(
        mensaje: 'Perfil sincronizado correctamente.',
      );

      await viewModel.sincronizar();

      expect(viewModel.state.estadoUi, PerfilUiEstadoDerivado.actualizado);
      expect(
        viewModel.state.mensaje,
        'Perfil sincronizado correctamente.',
      );
      expect(viewModel.state.ultimaSincronizacion, isNotNull);
    });

    test('refrescar() fuerza sincronización', () async {
      repository.resumen = buildResumen();
      repository.ultimaActualizacion = DateTime.now();
      repository.syncResult = PerfilResult.success(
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

      expect(viewModel.state.estadoUi, PerfilUiEstadoDerivado.offline);
      expect(viewModel.estaOffline, isTrue);
      expect(viewModel.tienePerfil, isTrue);
    });

    test('offline sin cache deja estado sinDatos', () async {
      networkMonitor.online = false;
      repository.resumen = const PerfilResumenModel(
        perfil: null,
        dispositivos: [],
        estado: PerfilEstadoDerivado.sinDatos,
      );

      await viewModel.cargar();

      expect(viewModel.state.estadoUi, PerfilUiEstadoDerivado.sinDatos);
      expect(viewModel.state.online, isFalse);
      expect(viewModel.tienePerfil, isFalse);
      expect(viewModel.state.resumen, isNull);
    });

    test('sincronizar() con error remoto conserva datos actuales', () async {
      repository.resumen = buildResumen(
        perfil: buildPerfil(id: 'cache'),
      );
      repository.ultimaActualizacion = DateTime.now();
      await viewModel.cargar();

      repository.syncResult = PerfilResult.failure(
        mensaje: 'Error al sincronizar el perfil.',
      );

      await viewModel.sincronizar();

      expect(viewModel.state.estadoUi, PerfilUiEstadoDerivado.error);
      expect(viewModel.state.resumen?.perfil?.id, 'cache');
      expect(viewModel.state.mensaje, 'Error al sincronizar el perfil.');
    });

    test('reconexión dispara sincronización con debounce', () async {
      repository.resumen = buildResumen();
      repository.ultimaActualizacion = DateTime.now();
      repository.syncResult = PerfilResult.success(
        mensaje: 'Sync reconexión.',
      );
      await viewModel.cargar();

      networkMonitor.emitConnectivity(false);
      networkMonitor.emitConnectivity(true);

      await Future<void>.delayed(const Duration(milliseconds: 600));

      expect(repository.syncCallCount, greaterThanOrEqualTo(1));
    });

    test('invalidación de estados obsoletos', () async {
      repository.perfilDelay = const Duration(milliseconds: 150);
      repository.resumen = buildResumen(
        perfil: buildPerfil(id: 'viejo'),
      );
      repository.ultimaActualizacion = DateTime.now();

      final primeraCarga = viewModel.cargar();
      viewModel.reiniciar();

      repository.resumen = buildResumen(
        perfil: buildPerfil(id: 'nuevo'),
      );
      await viewModel.cargar();
      await primeraCarga;

      expect(viewModel.state.resumen?.perfil?.id, 'nuevo');
    });

    test('reutilización de syncFuture evita syncs paralelas', () async {
      repository.resumen = buildResumen();
      repository.ultimaActualizacion = DateTime.now();
      repository.syncDelay = const Duration(milliseconds: 100);
      repository.syncResult = PerfilResult.success(
        mensaje: 'Sync única.',
      );

      final primeraSync = viewModel.sincronizar();
      final segundaSync = viewModel.sincronizar();

      await Future.wait([primeraSync, segundaSync]);

      expect(repository.syncCallCount, 1);
    });

    test('cargar() evita cargas paralelas', () async {
      repository.resumen = buildResumen();
      repository.ultimaActualizacion = DateTime.now();
      repository.perfilDelay = const Duration(milliseconds: 100);

      final primeraCarga = viewModel.cargar();
      await viewModel.cargar();
      await primeraCarga;

      expect(repository.perfilCallCount, 1);
    });

    test('reiniciar() restaura estado inicial', () async {
      repository.resumen = buildResumen();
      repository.ultimaActualizacion = DateTime.now();
      await viewModel.cargar();

      viewModel.reiniciar();

      expect(viewModel.state, PerfilState.initial());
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

class _FakePerfilRepository implements PerfilRepository {
  PerfilResumenModel resumen = const PerfilResumenModel(
    perfil: null,
    dispositivos: [],
    estado: PerfilEstadoDerivado.sinDatos,
  );

  DateTime? ultimaActualizacion;
  PerfilResult syncResult = PerfilResult.success(
    mensaje: 'Perfil sincronizado correctamente.',
  );

  Duration perfilDelay = Duration.zero;
  Duration syncDelay = Duration.zero;
  int syncCallCount = 0;
  int perfilCallCount = 0;

  @override
  Future<PerfilResumenModel> obtenerPerfil() async {
    perfilCallCount++;
    if (perfilDelay > Duration.zero) {
      await Future<void>.delayed(perfilDelay);
    }

    return resumen;
  }

  @override
  Future<PerfilResult> sincronizarPerfil() async {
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

  @override
  Future<void> eliminarCache(String clienteId) async {}
}
