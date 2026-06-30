class DashboardClienteModel {
  const DashboardClienteModel({
    required this.id,
    required this.nombres,
    required this.apellidos,
    required this.numeroDocumento,
    this.telefono,
    this.email,
    required this.estado,
  });

  final String id;
  final String nombres;
  final String apellidos;
  final String numeroDocumento;
  final String? telefono;
  final String? email;
  final String estado;

  String get nombreCompleto => '$nombres $apellidos'.trim();

  DashboardClienteModel copyWith({
    String? id,
    String? nombres,
    String? apellidos,
    String? numeroDocumento,
    String? telefono,
    String? email,
    String? estado,
    bool clearTelefono = false,
    bool clearEmail = false,
  }) {
    return DashboardClienteModel(
      id: id ?? this.id,
      nombres: nombres ?? this.nombres,
      apellidos: apellidos ?? this.apellidos,
      numeroDocumento: numeroDocumento ?? this.numeroDocumento,
      telefono: clearTelefono ? null : (telefono ?? this.telefono),
      email: clearEmail ? null : (email ?? this.email),
      estado: estado ?? this.estado,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DashboardClienteModel &&
            id == other.id &&
            nombres == other.nombres &&
            apellidos == other.apellidos &&
            numeroDocumento == other.numeroDocumento &&
            telefono == other.telefono &&
            email == other.email &&
            estado == other.estado;
  }

  @override
  int get hashCode => Object.hash(
        id,
        nombres,
        apellidos,
        numeroDocumento,
        telefono,
        email,
        estado,
      );
}
