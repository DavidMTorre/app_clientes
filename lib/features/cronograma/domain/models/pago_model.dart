class PagoModel {
  const PagoModel({
    required this.id,
    required this.creditoId,
    required this.clienteId,
    required this.montoPagado,
    required this.montoCapital,
    required this.montoInteres,
    required this.montoMora,
    required this.fechaPago,
    required this.estado,
    required this.createdAt,
    required this.updatedAt,
    this.cuotaId,
    this.numeroCuota,
    this.medioPago,
    this.canal,
    this.referenciaExterna,
    this.observaciones,
  });

  final String id;
  final String creditoId;
  final String clienteId;
  final String? cuotaId;
  final int? numeroCuota;
  final double montoPagado;
  final double montoCapital;
  final double montoInteres;
  final double montoMora;
  final DateTime fechaPago;
  final String? medioPago;
  final String? canal;
  final String? referenciaExterna;
  final String estado;
  final String? observaciones;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get tieneReferenciaExterna =>
      referenciaExterna != null && referenciaExterna!.isNotEmpty;

  bool get estaConfirmado => estado == 'confirmado';

  bool get estaAnulado => estado == 'anulado';

  bool get estaPendiente => estado == 'pendiente';

  bool get tieneCuotaAsociada => cuotaId != null;

  PagoModel copyWith({
    String? id,
    String? creditoId,
    String? clienteId,
    String? cuotaId,
    int? numeroCuota,
    double? montoPagado,
    double? montoCapital,
    double? montoInteres,
    double? montoMora,
    DateTime? fechaPago,
    String? medioPago,
    String? canal,
    String? referenciaExterna,
    String? estado,
    String? observaciones,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool clearCuotaId = false,
    bool clearNumeroCuota = false,
    bool clearMedioPago = false,
    bool clearCanal = false,
    bool clearReferenciaExterna = false,
    bool clearObservaciones = false,
  }) {
    return PagoModel(
      id: id ?? this.id,
      creditoId: creditoId ?? this.creditoId,
      clienteId: clienteId ?? this.clienteId,
      cuotaId: clearCuotaId ? null : (cuotaId ?? this.cuotaId),
      numeroCuota:
          clearNumeroCuota ? null : (numeroCuota ?? this.numeroCuota),
      montoPagado: montoPagado ?? this.montoPagado,
      montoCapital: montoCapital ?? this.montoCapital,
      montoInteres: montoInteres ?? this.montoInteres,
      montoMora: montoMora ?? this.montoMora,
      fechaPago: fechaPago ?? this.fechaPago,
      medioPago: clearMedioPago ? null : (medioPago ?? this.medioPago),
      canal: clearCanal ? null : (canal ?? this.canal),
      referenciaExterna: clearReferenciaExterna
          ? null
          : (referenciaExterna ?? this.referenciaExterna),
      estado: estado ?? this.estado,
      observaciones:
          clearObservaciones ? null : (observaciones ?? this.observaciones),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is PagoModel &&
            id == other.id &&
            creditoId == other.creditoId &&
            clienteId == other.clienteId &&
            cuotaId == other.cuotaId &&
            numeroCuota == other.numeroCuota &&
            montoPagado == other.montoPagado &&
            montoCapital == other.montoCapital &&
            montoInteres == other.montoInteres &&
            montoMora == other.montoMora &&
            fechaPago == other.fechaPago &&
            medioPago == other.medioPago &&
            canal == other.canal &&
            referenciaExterna == other.referenciaExterna &&
            estado == other.estado &&
            observaciones == other.observaciones &&
            createdAt == other.createdAt &&
            updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        creditoId,
        clienteId,
        cuotaId,
        numeroCuota,
        montoPagado,
        montoCapital,
        montoInteres,
        montoMora,
        fechaPago,
        medioPago,
        canal,
        referenciaExterna,
        estado,
        observaciones,
        createdAt,
        updatedAt,
      );
}
