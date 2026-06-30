import '../dashboard_cache_validator.dart';
import '../models/dashboard_estado_derivado.dart';

class DashboardDerivacionInput {
  const DashboardDerivacionInput({
    required this.tieneDatos,
    required this.online,
    required this.syncExitosa,
    required this.errorSync,
    this.ultimaActualizacion,
  });

  final bool tieneDatos;
  final bool online;
  final bool syncExitosa;
  final bool errorSync;
  final DateTime? ultimaActualizacion;
}

class DashboardDesactualizacionInput {
  const DashboardDesactualizacionInput({
    required this.tieneDatos,
    required this.online,
    required this.syncExitosa,
    required this.errorSync,
    this.ultimaActualizacion,
    this.now,
  });

  final bool tieneDatos;
  final bool online;
  final bool syncExitosa;
  final bool errorSync;
  final DateTime? ultimaActualizacion;
  final DateTime? now;
}

class DashboardMapper {
  DashboardMapper._();

  static DashboardEstadoDerivado derivarEstado(DashboardDerivacionInput input) {
    return calcularDesactualizacion(
      DashboardDesactualizacionInput(
        tieneDatos: input.tieneDatos,
        online: input.online,
        syncExitosa: input.syncExitosa,
        errorSync: input.errorSync,
        ultimaActualizacion: input.ultimaActualizacion,
      ),
    );
  }

  static DashboardEstadoDerivado calcularDesactualizacion(
    DashboardDesactualizacionInput input,
  ) {
    if (input.errorSync) {
      return DashboardEstadoDerivado.error;
    }

    if (!input.tieneDatos) {
      return DashboardEstadoDerivado.sinDatos;
    }

    if (!input.online) {
      return DashboardEstadoDerivado.offline;
    }

    if (input.ultimaActualizacion != null &&
        DashboardCacheValidator.esCacheExpirada(
          input.ultimaActualizacion!,
          now: input.now,
        )) {
      return DashboardEstadoDerivado.desactualizado;
    }

    if (!input.syncExitosa) {
      return DashboardEstadoDerivado.desactualizado;
    }

    return DashboardEstadoDerivado.actualizado;
  }
}
