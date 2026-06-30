class CreditoDetalleModel {
  const CreditoDetalleModel({
    required this.id,
    required this.numeroCredito,
    required this.producto,
    required this.montoDesembolsado,
    required this.plazoMeses,
    required this.tea,
    required this.tipoCuota,
    required this.garantia,
    required this.estado,
    required this.saldoActual,
    required this.cuotasTotal,
    required this.cuotasPagadas,
    required this.diasMora,
    required this.montoVencido,
    this.fechaDesembolso,
    this.fechaVencimiento,
  });

  final String id;
  final String numeroCredito;
  final String producto;
  final double montoDesembolsado;
  final int plazoMeses;
  final double tea;
  final String tipoCuota;
  final String garantia;
  final String estado;
  final DateTime? fechaDesembolso;
  final DateTime? fechaVencimiento;
  final double saldoActual;
  final int cuotasTotal;
  final int cuotasPagadas;
  final int diasMora;
  final double montoVencido;

  bool get estaEnMora => diasMora > 0;

  bool get estaCancelado => saldoActual <= 0;

  double get porcentajePagado {
    if (cuotasTotal <= 0) {
      return 0;
    }

    return (cuotasPagadas / cuotasTotal) * 100;
  }

  CreditoDetalleModel copyWith({
    String? id,
    String? numeroCredito,
    String? producto,
    double? montoDesembolsado,
    int? plazoMeses,
    double? tea,
    String? tipoCuota,
    String? garantia,
    String? estado,
    DateTime? fechaDesembolso,
    DateTime? fechaVencimiento,
    double? saldoActual,
    int? cuotasTotal,
    int? cuotasPagadas,
    int? diasMora,
    double? montoVencido,
    bool clearFechaDesembolso = false,
    bool clearFechaVencimiento = false,
  }) {
    return CreditoDetalleModel(
      id: id ?? this.id,
      numeroCredito: numeroCredito ?? this.numeroCredito,
      producto: producto ?? this.producto,
      montoDesembolsado: montoDesembolsado ?? this.montoDesembolsado,
      plazoMeses: plazoMeses ?? this.plazoMeses,
      tea: tea ?? this.tea,
      tipoCuota: tipoCuota ?? this.tipoCuota,
      garantia: garantia ?? this.garantia,
      estado: estado ?? this.estado,
      fechaDesembolso: clearFechaDesembolso
          ? null
          : (fechaDesembolso ?? this.fechaDesembolso),
      fechaVencimiento: clearFechaVencimiento
          ? null
          : (fechaVencimiento ?? this.fechaVencimiento),
      saldoActual: saldoActual ?? this.saldoActual,
      cuotasTotal: cuotasTotal ?? this.cuotasTotal,
      cuotasPagadas: cuotasPagadas ?? this.cuotasPagadas,
      diasMora: diasMora ?? this.diasMora,
      montoVencido: montoVencido ?? this.montoVencido,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CreditoDetalleModel &&
            id == other.id &&
            numeroCredito == other.numeroCredito &&
            producto == other.producto &&
            montoDesembolsado == other.montoDesembolsado &&
            plazoMeses == other.plazoMeses &&
            tea == other.tea &&
            tipoCuota == other.tipoCuota &&
            garantia == other.garantia &&
            estado == other.estado &&
            fechaDesembolso == other.fechaDesembolso &&
            fechaVencimiento == other.fechaVencimiento &&
            saldoActual == other.saldoActual &&
            cuotasTotal == other.cuotasTotal &&
            cuotasPagadas == other.cuotasPagadas &&
            diasMora == other.diasMora &&
            montoVencido == other.montoVencido;
  }

  @override
  int get hashCode => Object.hash(
        id,
        numeroCredito,
        producto,
        montoDesembolsado,
        plazoMeses,
        tea,
        tipoCuota,
        garantia,
        estado,
        fechaDesembolso,
        fechaVencimiento,
        saldoActual,
        cuotasTotal,
        cuotasPagadas,
        diasMora,
        montoVencido,
      );
}
