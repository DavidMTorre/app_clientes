class ClienteSesionModel {
  const ClienteSesionModel({
    required this.clienteId,
    required this.usuario,
    required this.tokenSesion,
    required this.fechaLogin,
    required this.recordarme,
  });

  final String clienteId;
  final String usuario;
  final String tokenSesion;
  final DateTime fechaLogin;
  final bool recordarme;

  ClienteSesionModel copyWith({
    String? clienteId,
    String? usuario,
    String? tokenSesion,
    DateTime? fechaLogin,
    bool? recordarme,
  }) {
    return ClienteSesionModel(
      clienteId: clienteId ?? this.clienteId,
      usuario: usuario ?? this.usuario,
      tokenSesion: tokenSesion ?? this.tokenSesion,
      fechaLogin: fechaLogin ?? this.fechaLogin,
      recordarme: recordarme ?? this.recordarme,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ClienteSesionModel &&
            clienteId == other.clienteId &&
            usuario == other.usuario &&
            tokenSesion == other.tokenSesion &&
            fechaLogin == other.fechaLogin &&
            recordarme == other.recordarme;
  }

  @override
  int get hashCode =>
      Object.hash(clienteId, usuario, tokenSesion, fechaLogin, recordarme);
}
