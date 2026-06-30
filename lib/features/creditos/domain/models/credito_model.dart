class CreditoModel {
  const CreditoModel({
    required this.id,
    required this.numeroCredito,
    required this.producto,
    required this.estado,
    required this.saldoActual,
    required this.cuotasPagadas,
    required this.cuotasTotal,
    required this.diasMora,
    required this.montoVencido,
    this.fechaVencimiento,
  });

  final String id;
  final String numeroCredito;
  final String producto;
  final String estado;
  final double saldoActual;
  final int cuotasPagadas;
  final int cuotasTotal;
  final int diasMora;
  final double montoVencido;
  final DateTime? fechaVencimiento;

  bool get estaEnMora => diasMora > 0;

  bool get estaCancelado => saldoActual <= 0;

  double get porcentajePagado {
    if (cuotasTotal <= 0) {
      return 0;
    }

    return (cuotasPagadas / cuotasTotal) * 100;
  }

  CreditoModel copyWith({
    String? id,
    String? numeroCredito,
    String? producto,
    String? estado,
    double? saldoActual,
    int? cuotasPagadas,
    int? cuotasTotal,
    int? diasMora,
    double? montoVencido,
    DateTime? fechaVencimiento,
    bool clearFechaVencimiento = false,
  }) {
    return CreditoModel(
      id: id ?? this.id,
      numeroCredito: numeroCredito ?? this.numeroCredito,
      producto: producto ?? this.producto,
      estado: estado ?? this.estado,
      saldoActual: saldoActual ?? this.saldoActual,
      cuotasPagadas: cuotasPagadas ?? this.cuotasPagadas,
      cuotasTotal: cuotasTotal ?? this.cuotasTotal,
      diasMora: diasMora ?? this.diasMora,
      montoVencido: montoVencido ?? this.montoVencido,
      fechaVencimiento: clearFechaVencimiento
          ? null
          : (fechaVencimiento ?? this.fechaVencimiento),
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CreditoModel &&
            id == other.id &&
            numeroCredito == other.numeroCredito &&
            producto == other.producto &&
            estado == other.estado &&
            saldoActual == other.saldoActual &&
            cuotasPagadas == other.cuotasPagadas &&
            cuotasTotal == other.cuotasTotal &&
            diasMora == other.diasMora &&
            montoVencido == other.montoVencido &&
            fechaVencimiento == other.fechaVencimiento;
  }

  @override
  int get hashCode => Object.hash(
        id,
        numeroCredito,
        producto,
        estado,
        saldoActual,
        cuotasPagadas,
        cuotasTotal,
        diasMora,
        montoVencido,
        fechaVencimiento,
      );
}
