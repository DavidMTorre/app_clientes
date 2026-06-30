class NotificacionModel {
  const NotificacionModel({
    required this.id,
    required this.clienteId,
    required this.titulo,
    required this.mensaje,
    required this.leida,
    required this.fechaEnvio,
  });

  final String id;
  final String clienteId;
  final String titulo;
  final String mensaje;
  final bool leida;
  final DateTime fechaEnvio;

  bool get estaLeida => leida;

  NotificacionModel copyWith({
    String? id,
    String? clienteId,
    String? titulo,
    String? mensaje,
    bool? leida,
    DateTime? fechaEnvio,
  }) {
    return NotificacionModel(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      titulo: titulo ?? this.titulo,
      mensaje: mensaje ?? this.mensaje,
      leida: leida ?? this.leida,
      fechaEnvio: fechaEnvio ?? this.fechaEnvio,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is NotificacionModel &&
            id == other.id &&
            clienteId == other.clienteId &&
            titulo == other.titulo &&
            mensaje == other.mensaje &&
            leida == other.leida &&
            fechaEnvio == other.fechaEnvio;
  }

  @override
  int get hashCode => Object.hash(
        id,
        clienteId,
        titulo,
        mensaje,
        leida,
        fechaEnvio,
      );
}
