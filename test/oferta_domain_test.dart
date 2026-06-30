import 'package:flutter_test/flutter_test.dart';

import 'package:app_clientes/features/ofertas/domain/models/credito_preaprobado_model.dart';
import 'package:app_clientes/features/ofertas/domain/models/oferta_estado_derivado.dart';
import 'package:app_clientes/features/ofertas/domain/models/oferta_model.dart';
import 'package:app_clientes/features/ofertas/domain/models/oferta_result.dart';
import 'package:app_clientes/features/ofertas/domain/models/ofertas_resumen_model.dart';
import 'package:app_clientes/features/ofertas/domain/services/oferta_mapper.dart';

void main() {
  OfertaModel buildOferta({
    bool activa = true,
    bool gestionada = false,
    DateTime? fechaVencimiento,
  }) {
    return OfertaModel(
      id: 'oferta-1',
      tipo: 'Refinanciamiento',
      activa: activa,
      gestionada: gestionada,
      createdAt: DateTime(2026, 6, 1),
      montoOfertado: 5000,
      fechaVencimiento: fechaVencimiento,
    );
  }

  CreditoPreaprobadoModel buildCreditoPreaprobado({
    bool vigenteEnRegistro = true,
    DateTime? fechaVencimiento,
    double montoMaximo = 10000,
  }) {
    return CreditoPreaprobadoModel(
      id: 'preaprobado-1',
      clienteId: 'cliente-1',
      montoMaximo: montoMaximo,
      vigenteEnRegistro: vigenteEnRegistro,
      scoreConfianza: 80,
      scoreTransaccional: 75,
      segmento: 'PYME',
      createdAt: DateTime(2026, 6, 1),
      fechaVencimiento: fechaVencimiento,
    );
  }

  group('OfertaModel getters', () {
    test('vigente refleja activa, gestionada y fecha de vencimiento', () {
      final ofertaVigente = buildOferta(
        fechaVencimiento: DateTime.now().add(const Duration(days: 10)),
      );
      final ofertaGestionada = buildOferta(gestionada: true);
      final ofertaVencida = buildOferta(
        fechaVencimiento: DateTime.now().subtract(const Duration(days: 1)),
      );

      expect(ofertaVigente.vigente, isTrue);
      expect(ofertaGestionada.vigente, isFalse);
      expect(ofertaVencida.vigente, isFalse);
    });

    test('vencida refleja inactiva o fecha expirada', () {
      final ofertaInactiva = buildOferta(activa: false);
      final ofertaExpirada = buildOferta(
        fechaVencimiento: DateTime.now().subtract(const Duration(days: 2)),
      );

      expect(ofertaInactiva.vencida, isTrue);
      expect(ofertaExpirada.vencida, isTrue);
    });

    test('diasRestantes calcula diferencia con fecha de vencimiento', () {
      final oferta = buildOferta(
        fechaVencimiento: DateTime(
          DateTime.now().year,
          DateTime.now().month,
          DateTime.now().day,
        ).add(const Duration(days: 7)),
      );

      expect(oferta.diasRestantes, 7);
    });
  });

  group('CreditoPreaprobadoModel getters', () {
    test('estaDisponible y vigente cuando registro vigente y no expirado', () {
      final credito = buildCreditoPreaprobado(
        fechaVencimiento: DateTime.now().add(const Duration(days: 30)),
      );

      expect(credito.vigente, isTrue);
      expect(credito.estaDisponible, isTrue);
      expect(credito.estaVencido, isFalse);
      expect(credito.montoDisponible, 10000);
    });

    test('estaVencido cuando fecha de vencimiento pasó', () {
      final credito = buildCreditoPreaprobado(
        fechaVencimiento: DateTime.now().subtract(const Duration(days: 1)),
      );

      expect(credito.estaVencido, isTrue);
      expect(credito.vigente, isFalse);
      expect(credito.montoDisponible, 0);
    });

    test('no disponible cuando vigenteEnRegistro es false', () {
      final credito = buildCreditoPreaprobado(vigenteEnRegistro: false);

      expect(credito.estaVencido, isTrue);
      expect(credito.estaDisponible, isFalse);
    });
  });

  group('OfertasResumenModel getters', () {
    test('totales y flags de contenido', () {
      final resumen = OfertasResumenModel(
        ofertas: [buildOferta()],
        creditosPreaprobados: [
          buildCreditoPreaprobado(),
          buildCreditoPreaprobado(vigenteEnRegistro: false),
        ],
        estado: OfertaEstadoDerivado.actualizado,
      );

      expect(resumen.totalOfertas, 1);
      expect(resumen.totalCreditosPreaprobados, 2);
      expect(resumen.tieneOfertas, isTrue);
      expect(resumen.tieneCreditosDisponibles, isTrue);
    });

    test('sin datos deja flags en false', () {
      const resumen = OfertasResumenModel(
        ofertas: [],
        creditosPreaprobados: [],
        estado: OfertaEstadoDerivado.sinDatos,
      );

      expect(resumen.tieneOfertas, isFalse);
      expect(resumen.tieneCreditosDisponibles, isFalse);
    });
  });

  group('OfertaResult', () {
    test('success marca operación exitosa', () {
      final result = OfertaResult.success(
        mensaje: 'Ofertas sincronizadas correctamente.',
      );

      expect(result.esExitoso, isTrue);
      expect(result.mensaje, 'Ofertas sincronizadas correctamente.');
      expect(result.estado, OfertaEstadoDerivado.actualizado);
    });

    test('failure marca operación fallida', () {
      final result = OfertaResult.failure(
        mensaje: 'Error al sincronizar ofertas.',
      );

      expect(result.esExitoso, isFalse);
      expect(result.estado, OfertaEstadoDerivado.error);
    });
  });

  group('OfertaEstadoDerivado extensiones', () {
    test('esValido incluye actualizado, desactualizado y offline', () {
      expect(OfertaEstadoDerivado.actualizado.esValido, isTrue);
      expect(OfertaEstadoDerivado.desactualizado.esValido, isTrue);
      expect(OfertaEstadoDerivado.offline.esValido, isTrue);
      expect(OfertaEstadoDerivado.sinDatos.esValido, isFalse);
      expect(OfertaEstadoDerivado.error.esValido, isFalse);
    });

    test('requiereSync incluye desactualizado y offline', () {
      expect(OfertaEstadoDerivado.desactualizado.requiereSync, isTrue);
      expect(OfertaEstadoDerivado.offline.requiereSync, isTrue);
      expect(OfertaEstadoDerivado.actualizado.requiereSync, isFalse);
    });
  });

  group('OfertaMapper.derivarEstado', () {
    test('prioriza errorSync', () {
      const input = OfertaDerivacionInput(
        online: true,
        tieneDatos: true,
        syncExitosa: true,
        errorSync: true,
      );

      expect(OfertaMapper.derivarEstado(input), OfertaEstadoDerivado.error);
    });

    test('retorna sinDatos cuando no hay información', () {
      const input = OfertaDerivacionInput(
        online: true,
        tieneDatos: false,
        syncExitosa: true,
        errorSync: false,
      );

      expect(OfertaMapper.derivarEstado(input), OfertaEstadoDerivado.sinDatos);
    });

    test('retorna offline sin conexión', () {
      const input = OfertaDerivacionInput(
        online: false,
        tieneDatos: true,
        syncExitosa: false,
        errorSync: false,
      );

      expect(OfertaMapper.derivarEstado(input), OfertaEstadoDerivado.offline);
    });

    test('retorna desactualizado si sync falló', () {
      const input = OfertaDerivacionInput(
        online: true,
        tieneDatos: true,
        syncExitosa: false,
        errorSync: false,
      );

      expect(
        OfertaMapper.derivarEstado(input),
        OfertaEstadoDerivado.desactualizado,
      );
    });

    test('retorna actualizado por defecto', () {
      const input = OfertaDerivacionInput(
        online: true,
        tieneDatos: true,
        syncExitosa: true,
        errorSync: false,
      );

      expect(
        OfertaMapper.derivarEstado(input),
        OfertaEstadoDerivado.actualizado,
      );
    });
  });
}
