class OfertaModel {
  const OfertaModel({
    required this.id,
    required this.tipo,
    required this.activa,
    required this.gestionada,
    required this.createdAt,
    this.asesorId,
    this.clienteId,
    this.montoOfertado,
    this.fechaVencimiento,
    this.fechaGestion,
  });

  final String id;
  final String? asesorId;
  final String? clienteId;
  final String tipo;
  final double? montoOfertado;
  final DateTime? fechaVencimiento;
  final bool activa;
  final bool gestionada;
  final DateTime? fechaGestion;
  final DateTime createdAt;

  bool get vigente {
    if (!activa || gestionada) {
      return false;
    }

    if (fechaVencimiento == null) {
      return true;
    }

    return !_esFechaAnteriorAHoy(fechaVencimiento!);
  }

  bool get vencida {
    if (!activa) {
      return true;
    }

    if (fechaVencimiento == null) {
      return false;
    }

    return _esFechaAnteriorAHoy(fechaVencimiento!);
  }

  int get diasRestantes {
    if (fechaVencimiento == null) {
      return 0;
    }

    final hoy = DateTime.now();
    final vencimiento = DateTime(
      fechaVencimiento!.year,
      fechaVencimiento!.month,
      fechaVencimiento!.day,
    );
    final referencia = DateTime(hoy.year, hoy.month, hoy.day);
    return vencimiento.difference(referencia).inDays;
  }

  OfertaModel copyWith({
    String? id,
    String? asesorId,
    String? clienteId,
    String? tipo,
    double? montoOfertado,
    DateTime? fechaVencimiento,
    bool? activa,
    bool? gestionada,
    DateTime? fechaGestion,
    DateTime? createdAt,
    bool clearAsesorId = false,
    bool clearClienteId = false,
    bool clearMontoOfertado = false,
    bool clearFechaVencimiento = false,
    bool clearFechaGestion = false,
  }) {
    return OfertaModel(
      id: id ?? this.id,
      asesorId: clearAsesorId ? null : (asesorId ?? this.asesorId),
      clienteId: clearClienteId ? null : (clienteId ?? this.clienteId),
      tipo: tipo ?? this.tipo,
      montoOfertado: clearMontoOfertado
          ? null
          : (montoOfertado ?? this.montoOfertado),
      fechaVencimiento: clearFechaVencimiento
          ? null
          : (fechaVencimiento ?? this.fechaVencimiento),
      activa: activa ?? this.activa,
      gestionada: gestionada ?? this.gestionada,
      fechaGestion:
          clearFechaGestion ? null : (fechaGestion ?? this.fechaGestion),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is OfertaModel &&
            id == other.id &&
            asesorId == other.asesorId &&
            clienteId == other.clienteId &&
            tipo == other.tipo &&
            montoOfertado == other.montoOfertado &&
            fechaVencimiento == other.fechaVencimiento &&
            activa == other.activa &&
            gestionada == other.gestionada &&
            fechaGestion == other.fechaGestion &&
            createdAt == other.createdAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        asesorId,
        clienteId,
        tipo,
        montoOfertado,
        fechaVencimiento,
        activa,
        gestionada,
        fechaGestion,
        createdAt,
      );

  static bool _esFechaAnteriorAHoy(DateTime fecha) {
    final hoy = DateTime.now();
    final referencia = DateTime(hoy.year, hoy.month, hoy.day);
    final comparacion = DateTime(fecha.year, fecha.month, fecha.day);
    return comparacion.isBefore(referencia);
  }
}
