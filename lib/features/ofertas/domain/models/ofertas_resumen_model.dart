import 'credito_preaprobado_model.dart';
import 'oferta_estado_derivado.dart';
import 'oferta_model.dart';

class OfertasResumenModel {
  const OfertasResumenModel({
    required this.ofertas,
    required this.creditosPreaprobados,
    required this.estado,
  });

  final List<OfertaModel> ofertas;
  final List<CreditoPreaprobadoModel> creditosPreaprobados;
  final OfertaEstadoDerivado estado;

  int get totalOfertas => ofertas.length;

  int get totalCreditosPreaprobados => creditosPreaprobados.length;

  bool get tieneOfertas => ofertas.isNotEmpty;

  bool get tieneCreditosDisponibles =>
      creditosPreaprobados.any((credito) => credito.estaDisponible);

  OfertasResumenModel copyWith({
    List<OfertaModel>? ofertas,
    List<CreditoPreaprobadoModel>? creditosPreaprobados,
    OfertaEstadoDerivado? estado,
  }) {
    return OfertasResumenModel(
      ofertas: ofertas ?? this.ofertas,
      creditosPreaprobados: creditosPreaprobados ?? this.creditosPreaprobados,
      estado: estado ?? this.estado,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is OfertasResumenModel &&
            _listEquals(ofertas, other.ofertas) &&
            _listEquals(creditosPreaprobados, other.creditosPreaprobados) &&
            estado == other.estado;
  }

  @override
  int get hashCode => Object.hash(
        Object.hashAll(ofertas),
        Object.hashAll(creditosPreaprobados),
        estado,
      );

  static bool _listEquals<T>(List<T> a, List<T> b) {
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
