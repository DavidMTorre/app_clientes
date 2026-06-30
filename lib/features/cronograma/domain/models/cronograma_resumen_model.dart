import 'cronograma_estado_derivado.dart';
import 'cuota_model.dart';

class CronogramaResumenModel {
  const CronogramaResumenModel({
    required this.cuotas,
    required this.estado,
  });

  final List<CuotaModel> cuotas;
  final CronogramaEstadoDerivado estado;

  int get totalCuotas => cuotas.length;

  int get cuotasPagadas => cuotas.where((cuota) => cuota.estaPagada).length;

  int get cuotasPendientes => cuotas.where((cuota) => !cuota.estaPagada).length;

  double get porcentajeAvance {
    if (totalCuotas <= 0) {
      return 0;
    }

    return (cuotasPagadas / totalCuotas) * 100;
  }

  CronogramaResumenModel copyWith({
    List<CuotaModel>? cuotas,
    CronogramaEstadoDerivado? estado,
  }) {
    return CronogramaResumenModel(
      cuotas: cuotas ?? this.cuotas,
      estado: estado ?? this.estado,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CronogramaResumenModel &&
            _listEquals(cuotas, other.cuotas) &&
            estado == other.estado;
  }

  @override
  int get hashCode => Object.hash(Object.hashAll(cuotas), estado);

  static bool _listEquals(List<CuotaModel> a, List<CuotaModel> b) {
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
