import 'dashboard_alerta_model.dart';
import 'dashboard_campana_model.dart';
import 'dashboard_cliente_model.dart';
import 'dashboard_credito_model.dart';
import 'dashboard_estado_derivado.dart';

class DashboardResumenModel {
  const DashboardResumenModel({
    required this.cliente,
    required this.creditos,
    required this.campanas,
    required this.alertas,
    required this.estado,
    this.ultimaActualizacion,
  });

  final DashboardClienteModel? cliente;
  final List<DashboardCreditoModel> creditos;
  final List<DashboardCampanaModel> campanas;
  final List<DashboardAlertaModel> alertas;
  final DashboardEstadoDerivado estado;
  final DateTime? ultimaActualizacion;

  int get totalCreditos => creditos.length;

  int get creditosEnMora => creditos.where((credito) => credito.estaEnMora).length;

  int get campanasActivas => campanas.where((campana) => campana.vigente).length;

  int get alertasPendientes =>
      alertas.where((alerta) => alerta.requiereAtencion).length;

  bool get tieneDatos =>
      cliente != null ||
      creditos.isNotEmpty ||
      campanas.isNotEmpty ||
      alertas.isNotEmpty;

  DashboardResumenModel copyWith({
    DashboardClienteModel? cliente,
    List<DashboardCreditoModel>? creditos,
    List<DashboardCampanaModel>? campanas,
    List<DashboardAlertaModel>? alertas,
    DashboardEstadoDerivado? estado,
    DateTime? ultimaActualizacion,
    bool clearCliente = false,
    bool clearUltimaActualizacion = false,
  }) {
    return DashboardResumenModel(
      cliente: clearCliente ? null : (cliente ?? this.cliente),
      creditos: creditos ?? this.creditos,
      campanas: campanas ?? this.campanas,
      alertas: alertas ?? this.alertas,
      estado: estado ?? this.estado,
      ultimaActualizacion: clearUltimaActualizacion
          ? null
          : (ultimaActualizacion ?? this.ultimaActualizacion),
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DashboardResumenModel &&
            cliente == other.cliente &&
            _listEquals(creditos, other.creditos) &&
            _listEquals(campanas, other.campanas) &&
            _listEquals(alertas, other.alertas) &&
            estado == other.estado &&
            ultimaActualizacion == other.ultimaActualizacion;
  }

  @override
  int get hashCode => Object.hash(
        cliente,
        Object.hashAll(creditos),
        Object.hashAll(campanas),
        Object.hashAll(alertas),
        estado,
        ultimaActualizacion,
      );

  static bool _listEquals<T>(List<T> a, List<T> b) {
    if (a.length != b.length) {
      return false;
    }

    for (var index = 0; index < a.length; index++) {
      if (a[index] != b[index]) {
        return false;
      }
    }

    return true;
  }
}
