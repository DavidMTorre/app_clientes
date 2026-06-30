import 'dispositivo_cliente_model.dart';
import 'perfil_cliente_model.dart';
import 'perfil_estado_derivado.dart';

class PerfilResumenModel {
  const PerfilResumenModel({
    required this.perfil,
    required this.dispositivos,
    required this.estado,
  });

  final PerfilClienteModel? perfil;
  final List<DispositivoClienteModel> dispositivos;
  final PerfilEstadoDerivado estado;

  bool get tienePerfil => perfil != null;

  bool get tieneDispositivos => dispositivos.isNotEmpty;

  int get cantidadDispositivos => dispositivos.length;

  PerfilResumenModel copyWith({
    PerfilClienteModel? perfil,
    List<DispositivoClienteModel>? dispositivos,
    PerfilEstadoDerivado? estado,
    bool clearPerfil = false,
  }) {
    return PerfilResumenModel(
      perfil: clearPerfil ? null : (perfil ?? this.perfil),
      dispositivos: dispositivos ?? this.dispositivos,
      estado: estado ?? this.estado,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is PerfilResumenModel &&
            perfil == other.perfil &&
            _listEquals(dispositivos, other.dispositivos) &&
            estado == other.estado;
  }

  @override
  int get hashCode => Object.hash(
        perfil,
        Object.hashAll(dispositivos),
        estado,
      );

  static bool _listEquals(
    List<DispositivoClienteModel> a,
    List<DispositivoClienteModel> b,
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
