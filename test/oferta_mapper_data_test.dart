import 'package:flutter_test/flutter_test.dart';

import 'package:app_clientes/features/ofertas/data/models/oferta_mapper_data.dart';
import 'package:app_clientes/features/ofertas/domain/models/credito_preaprobado_model.dart';
import 'package:app_clientes/features/ofertas/domain/models/oferta_model.dart';

void main() {
  group('OfertaMapperData', () {
    final sampleOfertaMap = {
      'id': 'oferta-1',
      'asesor_id': 'asesor-1',
      'cliente_id': 'cliente-1',
      'tipo': 'REFINANCIAMIENTO',
      'monto_ofertado': 15000.75,
      'fecha_vencimiento': '2026-12-31',
      'activa': true,
      'gestionada': false,
      'fecha_gestion': null,
      'created_at': '2026-06-01T10:00:00.000',
    };

    final samplePreaprobadoMap = {
      'id': 'preaprobado-1',
      'cliente_id': 'cliente-1',
      'asesor_id': 'asesor-1',
      'monto_maximo': 25000.50,
      'plazo_sugerido_meses': 24,
      'tea_referencial': 18.5,
      'score_confianza': 85,
      'vigente': true,
      'fecha_calculo': '2026-06-01',
      'fecha_vencimiento': '2026-12-31',
      'score_transaccional': 90,
      'segmento': 'PREMIUM',
      'ingreso_promedio_ref': 4500.25,
      'created_at': '2026-06-01T10:00:00.000',
    };

    test('toOfertaModel mapea campos de campanas_activas', () {
      final oferta = OfertaMapperData.toOfertaModel(sampleOfertaMap);

      expect(oferta, isA<OfertaModel>());
      expect(oferta.id, 'oferta-1');
      expect(oferta.asesorId, 'asesor-1');
      expect(oferta.clienteId, 'cliente-1');
      expect(oferta.tipo, 'REFINANCIAMIENTO');
      expect(oferta.montoOfertado, 15000.75);
      expect(oferta.fechaVencimiento, DateTime(2026, 12, 31));
      expect(oferta.activa, isTrue);
      expect(oferta.gestionada, isFalse);
      expect(oferta.fechaGestion, isNull);
      expect(oferta.createdAt, DateTime.parse('2026-06-01T10:00:00.000'));
    });

    test('toCreditoPreaprobadoModel mapea campos de creditos_preaprobados', () {
      final preaprobado =
          OfertaMapperData.toCreditoPreaprobadoModel(samplePreaprobadoMap);

      expect(preaprobado, isA<CreditoPreaprobadoModel>());
      expect(preaprobado.id, 'preaprobado-1');
      expect(preaprobado.clienteId, 'cliente-1');
      expect(preaprobado.asesorId, 'asesor-1');
      expect(preaprobado.montoMaximo, 25000.50);
      expect(preaprobado.plazoSugeridoMeses, 24);
      expect(preaprobado.teaReferencial, 18.5);
      expect(preaprobado.scoreConfianza, 85);
      expect(preaprobado.vigenteEnRegistro, isTrue);
      expect(preaprobado.fechaCalculo, DateTime(2026, 6, 1));
      expect(preaprobado.fechaVencimiento, DateTime(2026, 12, 31));
      expect(preaprobado.scoreTransaccional, 90);
      expect(preaprobado.segmento, 'PREMIUM');
      expect(preaprobado.ingresoPromedioRef, 4500.25);
      expect(
        preaprobado.createdAt,
        DateTime.parse('2026-06-01T10:00:00.000'),
      );
    });

    test('toOfertaModel tolera valores nulos sin lanzar excepciones', () {
      final oferta = OfertaMapperData.toOfertaModel({});

      expect(oferta.id, '');
      expect(oferta.tipo, '');
      expect(oferta.montoOfertado, isNull);
      expect(oferta.fechaVencimiento, isNull);
      expect(oferta.fechaGestion, isNull);
      expect(oferta.activa, isTrue);
      expect(oferta.gestionada, isFalse);
    });

    test('toCreditoPreaprobadoModel tolera fechas y doubles nulos', () {
      final preaprobado = OfertaMapperData.toCreditoPreaprobadoModel({});

      expect(preaprobado.id, '');
      expect(preaprobado.clienteId, '');
      expect(preaprobado.montoMaximo, 0);
      expect(preaprobado.plazoSugeridoMeses, isNull);
      expect(preaprobado.teaReferencial, isNull);
      expect(preaprobado.fechaCalculo, isNull);
      expect(preaprobado.fechaVencimiento, isNull);
      expect(preaprobado.ingresoPromedioRef, isNull);
      expect(preaprobado.scoreConfianza, 0);
      expect(preaprobado.scoreTransaccional, 0);
      expect(preaprobado.segmento, 'NO_APLICA');
      expect(preaprobado.vigenteEnRegistro, isTrue);
    });

    test('encodeOfertas y decodeOfertas preservan lista de ofertas', () {
      const ofertas = [
        {'id': 'oferta-1', 'tipo': 'CAMPANA'},
        {'id': 'oferta-2', 'tipo': 'PROMOCION'},
      ];

      final encoded = OfertaMapperData.encodeOfertas(ofertas);
      final decoded = OfertaMapperData.decodeOfertas(encoded);

      expect(decoded.length, 2);
      expect(decoded[0]['id'], 'oferta-1');
      expect(decoded[1]['tipo'], 'PROMOCION');
    });

    test('encodePreaprobados y decodePreaprobados preservan lista', () {
      const preaprobados = [
        {'id': 'pre-1', 'monto_maximo': 10000},
        {'id': 'pre-2', 'monto_maximo': 20000},
      ];

      final encoded = OfertaMapperData.encodePreaprobados(preaprobados);
      final decoded = OfertaMapperData.decodePreaprobados(encoded);

      expect(decoded.length, 2);
      expect(decoded[0]['id'], 'pre-1');
      expect(decoded[1]['monto_maximo'], 20000);
    });

    test('decodeOfertas retorna lista vacía cuando payload no tiene ofertas', () {
      final decoded = OfertaMapperData.decodeOfertas('{"ofertas":[]}');

      expect(decoded, isEmpty);
    });

    test('decodePreaprobados retorna lista vacía cuando payload está vacío', () {
      final decoded =
          OfertaMapperData.decodePreaprobados('{"preaprobados":[]}');

      expect(decoded, isEmpty);
    });

    test('toOfertaModels y toCreditoPreaprobadoModels manejan listas vacías', () {
      final ofertas = OfertaMapperData.toOfertaModels([]);
      final preaprobados = OfertaMapperData.toCreditoPreaprobadoModels([]);

      expect(ofertas, isEmpty);
      expect(preaprobados, isEmpty);
    });
  });
}
