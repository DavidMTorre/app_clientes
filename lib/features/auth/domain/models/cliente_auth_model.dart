class ClienteAuthModel {
  const ClienteAuthModel({
    required this.id,
    required this.clienteId,
    required this.usuario,
    required this.estado,
    this.ultimoLogin,
  });

  final String id;
  final String clienteId;
  final String usuario;
  final String estado;
  final DateTime? ultimoLogin;

  ClienteAuthModel copyWith({
    String? id,
    String? clienteId,
    String? usuario,
    String? estado,
    DateTime? ultimoLogin,
    bool clearUltimoLogin = false,
  }) {
    return ClienteAuthModel(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      usuario: usuario ?? this.usuario,
      estado: estado ?? this.estado,
      ultimoLogin: clearUltimoLogin ? null : (ultimoLogin ?? this.ultimoLogin),
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ClienteAuthModel &&
            id == other.id &&
            clienteId == other.clienteId &&
            usuario == other.usuario &&
            estado == other.estado &&
            ultimoLogin == other.ultimoLogin;
  }

  @override
  int get hashCode => Object.hash(id, clienteId, usuario, estado, ultimoLogin);
}
