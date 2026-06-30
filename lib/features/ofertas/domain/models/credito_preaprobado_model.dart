class CreditoPreaprobadoModel {
  const CreditoPreaprobadoModel({
    required this.id,
    required this.clienteId,
    required this.montoMaximo,
    required this.vigenteEnRegistro,
    required this.scoreConfianza,
    required this.scoreTransaccional,
    required this.segmento,
    required this.createdAt,
    this.asesorId,
    this.plazoSugeridoMeses,
    this.teaReferencial,
    this.fechaCalculo,
    this.fechaVencimiento,
    this.ingresoPromedioRef,
  });

  final String id;
  final String clienteId;
  final String? asesorId;
  final double montoMaximo;
  final int? plazoSugeridoMeses;
  final double? teaReferencial;
  final int scoreConfianza;
  final bool vigenteEnRegistro;
  final DateTime? fechaCalculo;
  final DateTime? fechaVencimiento;
  final int scoreTransaccional;
  final String segmento;
  final double? ingresoPromedioRef;
  final DateTime createdAt;

  bool get estaVencido {
    if (!vigenteEnRegistro) {
      return true;
    }

    if (fechaVencimiento == null) {
      return false;
    }

    return _esFechaAnteriorAHoy(fechaVencimiento!);
  }

  bool get vigente => vigenteEnRegistro && !estaVencido;

  bool get estaDisponible => vigente;

  double get montoDisponible => estaDisponible ? montoMaximo : 0;

  CreditoPreaprobadoModel copyWith({
    String? id,
    String? clienteId,
    String? asesorId,
    double? montoMaximo,
    int? plazoSugeridoMeses,
    double? teaReferencial,
    int? scoreConfianza,
    bool? vigenteEnRegistro,
    DateTime? fechaCalculo,
    DateTime? fechaVencimiento,
    int? scoreTransaccional,
    String? segmento,
    double? ingresoPromedioRef,
    DateTime? createdAt,
    bool clearAsesorId = false,
    bool clearPlazoSugeridoMeses = false,
    bool clearTeaReferencial = false,
    bool clearFechaCalculo = false,
    bool clearFechaVencimiento = false,
    bool clearIngresoPromedioRef = false,
  }) {
    return CreditoPreaprobadoModel(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      asesorId: clearAsesorId ? null : (asesorId ?? this.asesorId),
      montoMaximo: montoMaximo ?? this.montoMaximo,
      plazoSugeridoMeses: clearPlazoSugeridoMeses
          ? null
          : (plazoSugeridoMeses ?? this.plazoSugeridoMeses),
      teaReferencial:
          clearTeaReferencial ? null : (teaReferencial ?? this.teaReferencial),
      scoreConfianza: scoreConfianza ?? this.scoreConfianza,
      vigenteEnRegistro: vigenteEnRegistro ?? this.vigenteEnRegistro,
      fechaCalculo:
          clearFechaCalculo ? null : (fechaCalculo ?? this.fechaCalculo),
      fechaVencimiento: clearFechaVencimiento
          ? null
          : (fechaVencimiento ?? this.fechaVencimiento),
      scoreTransaccional: scoreTransaccional ?? this.scoreTransaccional,
      segmento: segmento ?? this.segmento,
      ingresoPromedioRef: clearIngresoPromedioRef
          ? null
          : (ingresoPromedioRef ?? this.ingresoPromedioRef),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CreditoPreaprobadoModel &&
            id == other.id &&
            clienteId == other.clienteId &&
            asesorId == other.asesorId &&
            montoMaximo == other.montoMaximo &&
            plazoSugeridoMeses == other.plazoSugeridoMeses &&
            teaReferencial == other.teaReferencial &&
            scoreConfianza == other.scoreConfianza &&
            vigenteEnRegistro == other.vigenteEnRegistro &&
            fechaCalculo == other.fechaCalculo &&
            fechaVencimiento == other.fechaVencimiento &&
            scoreTransaccional == other.scoreTransaccional &&
            segmento == other.segmento &&
            ingresoPromedioRef == other.ingresoPromedioRef &&
            createdAt == other.createdAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        clienteId,
        asesorId,
        montoMaximo,
        plazoSugeridoMeses,
        teaReferencial,
        scoreConfianza,
        vigenteEnRegistro,
        fechaCalculo,
        fechaVencimiento,
        scoreTransaccional,
        segmento,
        ingresoPromedioRef,
        createdAt,
      );

  static bool _esFechaAnteriorAHoy(DateTime fecha) {
    final hoy = DateTime.now();
    final referencia = DateTime(hoy.year, hoy.month, hoy.day);
    final comparacion = DateTime(fecha.year, fecha.month, fecha.day);
    return comparacion.isBefore(referencia);
  }
}
