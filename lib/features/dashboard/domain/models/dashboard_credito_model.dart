class DashboardCreditoModel {
  const DashboardCreditoModel({
    required this.id,
    required this.numeroCredito,
    required this.producto,
    required this.estado,
    required this.saldoActual,
    required this.montoDesembolsado,
    required this.diasMora,
    required this.montoVencido,
    this.fechaVencimiento,
  });

  final String id;
  final String numeroCredito;
  final String producto;
  final String estado;
  final double saldoActual;
  final double montoDesembolsado;
  final int diasMora;
  final double montoVencido;
  final DateTime? fechaVencimiento;

  bool get estaEnMora => diasMora > 0;

  bool get tieneDeudaPendiente => montoVencido > 0 || saldoActual > 0;

  DashboardCreditoModel copyWith({
    String? id,
    String? numeroCredito,
    String? producto,
    String? estado,
    double? saldoActual,
    double? montoDesembolsado,
    int? diasMora,
    double? montoVencido,
    DateTime? fechaVencimiento,
    bool clearFechaVencimiento = false,
  }) {
    return DashboardCreditoModel(
      id: id ?? this.id,
      numeroCredito: numeroCredito ?? this.numeroCredito,
      producto: producto ?? this.producto,
      estado: estado ?? this.estado,
      saldoActual: saldoActual ?? this.saldoActual,
      montoDesembolsado: montoDesembolsado ?? this.montoDesembolsado,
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
        other is DashboardCreditoModel &&
            id == other.id &&
            numeroCredito == other.numeroCredito &&
            producto == other.producto &&
            estado == other.estado &&
            saldoActual == other.saldoActual &&
            montoDesembolsado == other.montoDesembolsado &&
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
        montoDesembolsado,
        diasMora,
        montoVencido,
        fechaVencimiento,
      );
}
