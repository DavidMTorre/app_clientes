import 'notificacion_estado_derivado.dart';
import 'notificacion_model.dart';

class NotificacionesResumenModel {
  const NotificacionesResumenModel({
    required this.notificaciones,
    required this.total,
    required this.noLeidas,
    required this.leidas,
    required this.estado,
  });

  final List<NotificacionModel> notificaciones;
  final int total;
  final int noLeidas;
  final int leidas;
  final NotificacionEstadoDerivado estado;

  bool get tieneNoLeidas => noLeidas > 0;

  double get porcentajeLeidas {
    if (total <= 0) {
      return 0;
    }

    return (leidas / total) * 100;
  }

  NotificacionesResumenModel copyWith({
    List<NotificacionModel>? notificaciones,
    int? total,
    int? noLeidas,
    int? leidas,
    NotificacionEstadoDerivado? estado,
  }) {
    return NotificacionesResumenModel(
      notificaciones: notificaciones ?? this.notificaciones,
      total: total ?? this.total,
      noLeidas: noLeidas ?? this.noLeidas,
      leidas: leidas ?? this.leidas,
      estado: estado ?? this.estado,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is NotificacionesResumenModel &&
            _listEquals(notificaciones, other.notificaciones) &&
            total == other.total &&
            noLeidas == other.noLeidas &&
            leidas == other.leidas &&
            estado == other.estado;
  }

  @override
  int get hashCode => Object.hash(
        Object.hashAll(notificaciones),
        total,
        noLeidas,
        leidas,
        estado,
      );

  static bool _listEquals(
    List<NotificacionModel> a,
    List<NotificacionModel> b,
  ) {
    if (a.length != b.length) {
      return false;
    }

    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) {
        return false;
      }
    }

    return true;
  }
}
