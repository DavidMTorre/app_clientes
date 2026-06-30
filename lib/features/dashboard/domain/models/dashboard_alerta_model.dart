class DashboardAlertaModel {
  const DashboardAlertaModel({
    required this.id,
    required this.tipoAlerta,
    required this.mensaje,
    required this.leida,
    required this.fechaCreacion,
  });

  final String id;
  final String tipoAlerta;
  final String mensaje;
  final bool leida;
  final DateTime fechaCreacion;

  bool get requiereAtencion => !leida;

  DashboardAlertaModel copyWith({
    String? id,
    String? tipoAlerta,
    String? mensaje,
    bool? leida,
    DateTime? fechaCreacion,
  }) {
    return DashboardAlertaModel(
      id: id ?? this.id,
      tipoAlerta: tipoAlerta ?? this.tipoAlerta,
      mensaje: mensaje ?? this.mensaje,
      leida: leida ?? this.leida,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DashboardAlertaModel &&
            id == other.id &&
            tipoAlerta == other.tipoAlerta &&
            mensaje == other.mensaje &&
            leida == other.leida &&
            fechaCreacion == other.fechaCreacion;
  }

  @override
  int get hashCode =>
      Object.hash(id, tipoAlerta, mensaje, leida, fechaCreacion);
}
