class PerfilClienteModel {
  const PerfilClienteModel({
    required this.id,
    required this.nombres,
    required this.apellidos,
    required this.tipoDocumento,
    required this.numeroDocumento,
    required this.estado,
    required this.enListaNegra,
    required this.createdAt,
    required this.updatedAt,
    this.fechaNacimiento,
    this.telefono,
    this.email,
    this.direccion,
    this.estadoCivil,
    this.gradoInstruccion,
    this.tipoNegocio,
    this.nombreNegocio,
    this.actividadEconomica,
    this.antiguedadNegocioMeses,
    this.ingresosEstimados,
    this.calificacionSbs,
    this.numEntidadesSbs,
    this.deudaTotalSbs,
    this.motivoListaNegra,
    this.asesorId,
    this.agenciaId,
  });

  final String id;
  final String nombres;
  final String apellidos;
  final String tipoDocumento;
  final String numeroDocumento;
  final DateTime? fechaNacimiento;
  final String? telefono;
  final String? email;
  final String? direccion;
  final String? estadoCivil;
  final String? gradoInstruccion;
  final String? tipoNegocio;
  final String? nombreNegocio;
  final String? actividadEconomica;
  final int? antiguedadNegocioMeses;
  final double? ingresosEstimados;
  final String? calificacionSbs;
  final int? numEntidadesSbs;
  final double? deudaTotalSbs;
  final String estado;
  final bool enListaNegra;
  final String? motivoListaNegra;
  final String? asesorId;
  final String? agenciaId;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get nombreCompleto => '$nombres $apellidos'.trim();

  bool get tieneTelefono => telefono != null && telefono!.trim().isNotEmpty;

  bool get tieneEmail => email != null && email!.trim().isNotEmpty;

  bool get tieneDireccion => direccion != null && direccion!.trim().isNotEmpty;

  bool get tieneNegocio {
    final tieneNombre = nombreNegocio != null && nombreNegocio!.trim().isNotEmpty;
    final tieneTipo = tipoNegocio != null && tipoNegocio!.trim().isNotEmpty;
    return tieneNombre || tieneTipo;
  }

  bool get estaActivo => estado.trim().toLowerCase() == 'activo';

  bool get estaEnListaNegra => enListaNegra;

  PerfilClienteModel copyWith({
    String? id,
    String? nombres,
    String? apellidos,
    String? tipoDocumento,
    String? numeroDocumento,
    DateTime? fechaNacimiento,
    String? telefono,
    String? email,
    String? direccion,
    String? estadoCivil,
    String? gradoInstruccion,
    String? tipoNegocio,
    String? nombreNegocio,
    String? actividadEconomica,
    int? antiguedadNegocioMeses,
    double? ingresosEstimados,
    String? calificacionSbs,
    int? numEntidadesSbs,
    double? deudaTotalSbs,
    String? estado,
    bool? enListaNegra,
    String? motivoListaNegra,
    String? asesorId,
    String? agenciaId,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool clearFechaNacimiento = false,
    bool clearTelefono = false,
    bool clearEmail = false,
    bool clearDireccion = false,
    bool clearEstadoCivil = false,
    bool clearGradoInstruccion = false,
    bool clearTipoNegocio = false,
    bool clearNombreNegocio = false,
    bool clearActividadEconomica = false,
    bool clearAntiguedadNegocioMeses = false,
    bool clearIngresosEstimados = false,
    bool clearCalificacionSbs = false,
    bool clearNumEntidadesSbs = false,
    bool clearDeudaTotalSbs = false,
    bool clearMotivoListaNegra = false,
    bool clearAsesorId = false,
    bool clearAgenciaId = false,
  }) {
    return PerfilClienteModel(
      id: id ?? this.id,
      nombres: nombres ?? this.nombres,
      apellidos: apellidos ?? this.apellidos,
      tipoDocumento: tipoDocumento ?? this.tipoDocumento,
      numeroDocumento: numeroDocumento ?? this.numeroDocumento,
      fechaNacimiento: clearFechaNacimiento
          ? null
          : (fechaNacimiento ?? this.fechaNacimiento),
      telefono: clearTelefono ? null : (telefono ?? this.telefono),
      email: clearEmail ? null : (email ?? this.email),
      direccion: clearDireccion ? null : (direccion ?? this.direccion),
      estadoCivil:
          clearEstadoCivil ? null : (estadoCivil ?? this.estadoCivil),
      gradoInstruccion: clearGradoInstruccion
          ? null
          : (gradoInstruccion ?? this.gradoInstruccion),
      tipoNegocio:
          clearTipoNegocio ? null : (tipoNegocio ?? this.tipoNegocio),
      nombreNegocio:
          clearNombreNegocio ? null : (nombreNegocio ?? this.nombreNegocio),
      actividadEconomica: clearActividadEconomica
          ? null
          : (actividadEconomica ?? this.actividadEconomica),
      antiguedadNegocioMeses: clearAntiguedadNegocioMeses
          ? null
          : (antiguedadNegocioMeses ?? this.antiguedadNegocioMeses),
      ingresosEstimados: clearIngresosEstimados
          ? null
          : (ingresosEstimados ?? this.ingresosEstimados),
      calificacionSbs:
          clearCalificacionSbs ? null : (calificacionSbs ?? this.calificacionSbs),
      numEntidadesSbs:
          clearNumEntidadesSbs ? null : (numEntidadesSbs ?? this.numEntidadesSbs),
      deudaTotalSbs:
          clearDeudaTotalSbs ? null : (deudaTotalSbs ?? this.deudaTotalSbs),
      estado: estado ?? this.estado,
      enListaNegra: enListaNegra ?? this.enListaNegra,
      motivoListaNegra: clearMotivoListaNegra
          ? null
          : (motivoListaNegra ?? this.motivoListaNegra),
      asesorId: clearAsesorId ? null : (asesorId ?? this.asesorId),
      agenciaId: clearAgenciaId ? null : (agenciaId ?? this.agenciaId),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is PerfilClienteModel &&
            id == other.id &&
            nombres == other.nombres &&
            apellidos == other.apellidos &&
            tipoDocumento == other.tipoDocumento &&
            numeroDocumento == other.numeroDocumento &&
            fechaNacimiento == other.fechaNacimiento &&
            telefono == other.telefono &&
            email == other.email &&
            direccion == other.direccion &&
            estadoCivil == other.estadoCivil &&
            gradoInstruccion == other.gradoInstruccion &&
            tipoNegocio == other.tipoNegocio &&
            nombreNegocio == other.nombreNegocio &&
            actividadEconomica == other.actividadEconomica &&
            antiguedadNegocioMeses == other.antiguedadNegocioMeses &&
            ingresosEstimados == other.ingresosEstimados &&
            calificacionSbs == other.calificacionSbs &&
            numEntidadesSbs == other.numEntidadesSbs &&
            deudaTotalSbs == other.deudaTotalSbs &&
            estado == other.estado &&
            enListaNegra == other.enListaNegra &&
            motivoListaNegra == other.motivoListaNegra &&
            asesorId == other.asesorId &&
            agenciaId == other.agenciaId &&
            createdAt == other.createdAt &&
            updatedAt == other.updatedAt;
  }

  @override
  int get hashCode => Object.hash(
        Object.hash(
          id,
          nombres,
          apellidos,
          tipoDocumento,
          numeroDocumento,
          fechaNacimiento,
          telefono,
          email,
          direccion,
          estadoCivil,
          gradoInstruccion,
          tipoNegocio,
          nombreNegocio,
        ),
        Object.hash(
          actividadEconomica,
          antiguedadNegocioMeses,
          ingresosEstimados,
          calificacionSbs,
          numEntidadesSbs,
          deudaTotalSbs,
          estado,
          enListaNegra,
          motivoListaNegra,
          asesorId,
          agenciaId,
          createdAt,
          updatedAt,
        ),
      );
}
