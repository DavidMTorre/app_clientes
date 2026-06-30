import '../../domain/models/credito_detalle_model.dart';

import '../../domain/models/credito_estado_derivado.dart';

import '../../domain/models/credito_model.dart';



enum CreditoUiEstadoDerivado {

  cargando,

  mostrandoCache,

  sincronizando,

  actualizado,

  offline,

  sinDatos,

  error,

}



class CreditoState {

  const CreditoState({

    required this.isLoading,

    required this.isLoadingDetalle,

    required this.estadoDominio,

    required this.estadoUi,

    required this.creditos,

    required this.detalleSeleccionado,

    required this.mensaje,

    required this.ultimaActualizacion,

    required this.online,

    required this.ultimaSincronizacion,

  });



  final bool isLoading;

  final bool isLoadingDetalle;

  final CreditoEstadoDerivado estadoDominio;

  final CreditoUiEstadoDerivado estadoUi;

  final List<CreditoModel> creditos;

  final CreditoDetalleModel? detalleSeleccionado;

  final String? mensaje;

  final DateTime? ultimaActualizacion;

  final bool online;

  final DateTime? ultimaSincronizacion;



  factory CreditoState.initial() {

    return const CreditoState(

      isLoading: false,

      isLoadingDetalle: false,

      estadoDominio: CreditoEstadoDerivado.sinDatos,

      estadoUi: CreditoUiEstadoDerivado.sinDatos,

      creditos: [],

      detalleSeleccionado: null,

      mensaje: null,

      ultimaActualizacion: null,

      online: true,

      ultimaSincronizacion: null,

    );

  }



  CreditoState copyWith({

    bool? isLoading,

    bool? isLoadingDetalle,

    CreditoEstadoDerivado? estadoDominio,

    CreditoUiEstadoDerivado? estadoUi,

    List<CreditoModel>? creditos,

    CreditoDetalleModel? detalleSeleccionado,

    String? mensaje,

    DateTime? ultimaActualizacion,

    bool? online,

    DateTime? ultimaSincronizacion,

    bool clearDetalle = false,

    bool clearMensaje = false,

    bool clearUltimaActualizacion = false,

    bool clearUltimaSincronizacion = false,

  }) {

    return CreditoState(

      isLoading: isLoading ?? this.isLoading,

      isLoadingDetalle: isLoadingDetalle ?? this.isLoadingDetalle,

      estadoDominio: estadoDominio ?? this.estadoDominio,

      estadoUi: estadoUi ?? this.estadoUi,

      creditos: creditos ?? this.creditos,

      detalleSeleccionado:

          clearDetalle ? null : (detalleSeleccionado ?? this.detalleSeleccionado),

      mensaje: clearMensaje ? null : (mensaje ?? this.mensaje),

      ultimaActualizacion: clearUltimaActualizacion

          ? null

          : (ultimaActualizacion ?? this.ultimaActualizacion),

      online: online ?? this.online,

      ultimaSincronizacion: clearUltimaSincronizacion

          ? null

          : (ultimaSincronizacion ?? this.ultimaSincronizacion),

    );

  }



  @override

  bool operator ==(Object other) {

    return identical(this, other) ||

        other is CreditoState &&

            isLoading == other.isLoading &&

            isLoadingDetalle == other.isLoadingDetalle &&

            estadoDominio == other.estadoDominio &&

            estadoUi == other.estadoUi &&

            _listEquals(creditos, other.creditos) &&

            detalleSeleccionado == other.detalleSeleccionado &&

            mensaje == other.mensaje &&

            ultimaActualizacion == other.ultimaActualizacion &&

            online == other.online &&

            ultimaSincronizacion == other.ultimaSincronizacion;

  }



  @override

  int get hashCode => Object.hash(

        isLoading,

        isLoadingDetalle,

        estadoDominio,

        estadoUi,

        Object.hashAll(creditos),

        detalleSeleccionado,

        mensaje,

        ultimaActualizacion,

        online,

        ultimaSincronizacion,

      );



  static bool _listEquals(List<CreditoModel> a, List<CreditoModel> b) {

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


