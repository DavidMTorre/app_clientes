class DispositivoClienteModel {
  const DispositivoClienteModel({
    required this.id,
    required this.clienteId,
    required this.tokenFcm,
    required this.activo,
    required this.createdAt,
    this.plataforma,
  });

  final String id;
  final String clienteId;
  final String tokenFcm;
  final String? plataforma;
  final bool activo;
  final DateTime createdAt;

  bool get estaActivo => activo;

  bool get esAndroid => _normalizarPlataforma() == 'android';

  bool get esIOS => _normalizarPlataforma() == 'ios';

  DispositivoClienteModel copyWith({
    String? id,
    String? clienteId,
    String? tokenFcm,
    String? plataforma,
    bool? activo,
    DateTime? createdAt,
    bool clearPlataforma = false,
  }) {
    return DispositivoClienteModel(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      tokenFcm: tokenFcm ?? this.tokenFcm,
      plataforma: clearPlataforma ? null : (plataforma ?? this.plataforma),
      activo: activo ?? this.activo,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DispositivoClienteModel &&
            id == other.id &&
            clienteId == other.clienteId &&
            tokenFcm == other.tokenFcm &&
            plataforma == other.plataforma &&
            activo == other.activo &&
            createdAt == other.createdAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        clienteId,
        tokenFcm,
        plataforma,
        activo,
        createdAt,
      );

  String? _normalizarPlataforma() {
    return plataforma?.trim().toLowerCase();
  }
}
