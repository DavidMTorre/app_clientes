class CuotaModel {
  const CuotaModel({
    required this.id,
    required this.creditoId,
    required this.clienteId,
    required this.numeroCuota,
    required this.fechaVencimiento,
    required this.montoCuota,
    required this.montoCapital,
    required this.montoInteres,
    required this.montoMora,
    required this.otrosCargos,
    required this.estado,
    required this.montoPagado,
    required this.diasMora,
    required this.notificada,
    required this.createdAt,
    required this.updatedAt,
    this.saldoCapital,
    this.fechaPago,
    this.fechaUltimaNotificacion,
  });

  final String id;
  final String creditoId;
  final String clienteId;
  final int numeroCuota;
  final DateTime fechaVencimiento;
  final double montoCuota;
  final double montoCapital;
  final double montoInteres;
  final double montoMora;
  final double otrosCargos;
  final double? saldoCapital;
  final String estado;
  final double montoPagado;
  final DateTime? fechaPago;
  final int diasMora;
  final bool notificada;
  final DateTime? fechaUltimaNotificacion;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get estaPagada => estado == 'pagada';

  bool get estaVencida => estado == 'vencida';

  bool get estaPendiente => estado == 'pendiente';

  bool get estaParcial => estado == 'parcial';

  int get diasRestantes {
    final hoy = DateTime.now();
    final vencimiento = DateTime(
      fechaVencimiento.year,
      fechaVencimiento.month,
      fechaVencimiento.day,
    );
    final referencia = DateTime(hoy.year, hoy.month, hoy.day);
    return vencimiento.difference(referencia).inDays;
  }

  CuotaModel copyWith({
    String? id,
    String? creditoId,
    String? clienteId,
    int? numeroCuota,
    DateTime? fechaVencimiento,
    double? montoCuota,
    double? montoCapital,
    double? montoInteres,
    double? montoMora,
    double? otrosCargos,
    double? saldoCapital,
    String? estado,
    double? montoPagado,
    DateTime? fechaPago,
    int? diasMora,
    bool? notificada,
    DateTime? fechaUltimaNotificacion,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool clearSaldoCapital = false,
    bool clearFechaPago = false,
    bool clearFechaUltimaNotificacion = false,
  }) {
    return CuotaModel(
      id: id ?? this.id,
      creditoId: creditoId ?? this.creditoId,
      clienteId: clienteId ?? this.clienteId,
      numeroCuota: numeroCuota ?? this.numeroCuota,
      fechaVencimiento: fechaVencimiento ?? this.fechaVencimiento,
      montoCuota: montoCuota ?? this.montoCuota,
      montoCapital: montoCapital ?? this.montoCapital,
      montoInteres: montoInteres ?? this.montoInteres,
      montoMora: montoMora ?? this.montoMora,
      otrosCargos: otrosCargos ?? this.otrosCargos,
      saldoCapital:
          clearSaldoCapital ? null : (saldoCapital ?? this.saldoCapital),
      estado: estado ?? this.estado,
      montoPagado: montoPagado ?? this.montoPagado,
      fechaPago: clearFechaPago ? null : (fechaPago ?? this.fechaPago),
      diasMora: diasMora ?? this.diasMora,
      notificada: notificada ?? this.notificada,
      fechaUltimaNotificacion: clearFechaUltimaNotificacion
          ? null
          : (fechaUltimaNotificacion ?? this.fechaUltimaNotificacion),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CuotaModel &&
            id == other.id &&
            creditoId == other.creditoId &&
            clienteId == other.clienteId &&
            numeroCuota == other.numeroCuota &&
            fechaVencimiento == other.fechaVencimiento &&
            montoCuota == other.montoCuota &&
            montoCapital == other.montoCapital &&
            montoInteres == other.montoInteres &&
            montoMora == other.montoMora &&
            otrosCargos == other.otrosCargos &&
            saldoCapital == other.saldoCapital &&
            estado == other.estado &&
            montoPagado == other.montoPagado &&
            fechaPago == other.fechaPago &&
            diasMora == other.diasMora &&
            notificada == other.notificada &&
            fechaUltimaNotificacion == other.fechaUltimaNotificacion &&
            createdAt == other.createdAt &&
            updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        creditoId,
        clienteId,
        numeroCuota,
        fechaVencimiento,
        montoCuota,
        montoCapital,
        montoInteres,
        montoMora,
        otrosCargos,
        saldoCapital,
        estado,
        montoPagado,
        fechaPago,
        diasMora,
        notificada,
        fechaUltimaNotificacion,
        createdAt,
        updatedAt,
      );
}
