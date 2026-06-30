class DashboardCampanaModel {
  const DashboardCampanaModel({
    required this.id,
    required this.tipo,
    this.montoOfertado,
    this.fechaVencimiento,
    required this.activa,
    required this.gestionada,
  });

  final String id;
  final String tipo;
  final double? montoOfertado;
  final DateTime? fechaVencimiento;
  final bool activa;
  final bool gestionada;

  bool get vigente {
    if (!activa || gestionada) {
      return false;
    }

    if (fechaVencimiento == null) {
      return true;
    }

    final today = DateTime.now();
    final expiration = DateTime(
      fechaVencimiento!.year,
      fechaVencimiento!.month,
      fechaVencimiento!.day,
    );
    final current = DateTime(today.year, today.month, today.day);

    return !current.isAfter(expiration);
  }

  DashboardCampanaModel copyWith({
    String? id,
    String? tipo,
    double? montoOfertado,
    DateTime? fechaVencimiento,
    bool? activa,
    bool? gestionada,
    bool clearMontoOfertado = false,
    bool clearFechaVencimiento = false,
  }) {
    return DashboardCampanaModel(
      id: id ?? this.id,
      tipo: tipo ?? this.tipo,
      montoOfertado:
          clearMontoOfertado ? null : (montoOfertado ?? this.montoOfertado),
      fechaVencimiento: clearFechaVencimiento
          ? null
          : (fechaVencimiento ?? this.fechaVencimiento),
      activa: activa ?? this.activa,
      gestionada: gestionada ?? this.gestionada,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DashboardCampanaModel &&
            id == other.id &&
            tipo == other.tipo &&
            montoOfertado == other.montoOfertado &&
            fechaVencimiento == other.fechaVencimiento &&
            activa == other.activa &&
            gestionada == other.gestionada;
  }

  @override
  int get hashCode => Object.hash(
        id,
        tipo,
        montoOfertado,
        fechaVencimiento,
        activa,
        gestionada,
      );
}
