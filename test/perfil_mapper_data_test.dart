import 'package:flutter_test/flutter_test.dart';

import 'package:app_clientes/features/perfil/data/models/perfil_mapper_data.dart';
import 'package:app_clientes/features/perfil/domain/models/dispositivo_cliente_model.dart';
import 'package:app_clientes/features/perfil/domain/models/perfil_cliente_model.dart';

void main() {
  group('PerfilMapperData', () {
    final samplePerfilMap = {
      'id': 'cliente-1',
      'numero_documento': '12345678',
      'tipo_documento': 'DNI',
      'nombres': 'Juan',
      'apellidos': 'Pérez',
      'fecha_nacimiento': '1990-05-15',
      'estado_civil': 'SOLTERO',
      'grado_instruccion': 'SUPERIOR',
      'telefono': '999888777',
      'email': 'juan@example.com',
      'direccion': 'Av. Principal 123',
      'tipo_negocio': 'COMERCIO',
      'nombre_negocio': 'Tienda JP',
      'actividad_economica_ciiu': '4711',
      'antiguedad_negocio_meses': 24,
      'ingresos_estimados': 3500.50,
      'calificacion_sbs': 'Normal',
      'num_entidades_sbs': 2,
      'deuda_total_sbs': 1200.75,
      'asesor_id': 'asesor-1',
      'agencia_id': 'agencia-1',
      'estado': 'activo',
      'en_lista_negra': false,
      'motivo_lista_negra': null,
      'created_at': '2026-01-01T10:00:00.000',
      'updated_at': '2026-06-01T10:00:00.000',
    };

    final sampleDispositivoMap = {
      'id': 'dispositivo-1',
      'cliente_id': 'cliente-1',
      'token_fcm': 'token-fcm-abc',
      'plataforma': 'android',
      'activo': true,
      'created_at': '2026-06-01T10:00:00.000',
    };

    test('toPerfilClienteModel mapea campos de clientes', () {
      final perfil = PerfilMapperData.toPerfilClienteModel(samplePerfilMap);

      expect(perfil, isA<PerfilClienteModel>());
      expect(perfil.id, 'cliente-1');
      expect(perfil.nombres, 'Juan');
      expect(perfil.apellidos, 'Pérez');
      expect(perfil.tipoDocumento, 'DNI');
      expect(perfil.numeroDocumento, '12345678');
      expect(perfil.fechaNacimiento, DateTime(1990, 5, 15));
      expect(perfil.telefono, '999888777');
      expect(perfil.email, 'juan@example.com');
      expect(perfil.direccion, 'Av. Principal 123');
      expect(perfil.tipoNegocio, 'COMERCIO');
      expect(perfil.nombreNegocio, 'Tienda JP');
      expect(perfil.actividadEconomica, '4711');
      expect(perfil.antiguedadNegocioMeses, 24);
      expect(perfil.ingresosEstimados, 3500.50);
      expect(perfil.calificacionSbs, 'Normal');
      expect(perfil.numEntidadesSbs, 2);
      expect(perfil.deudaTotalSbs, 1200.75);
      expect(perfil.asesorId, 'asesor-1');
      expect(perfil.agenciaId, 'agencia-1');
      expect(perfil.estado, 'activo');
      expect(perfil.enListaNegra, isFalse);
      expect(perfil.motivoListaNegra, isNull);
      expect(perfil.createdAt, DateTime.parse('2026-01-01T10:00:00.000'));
      expect(perfil.updatedAt, DateTime.parse('2026-06-01T10:00:00.000'));
    });

    test('toDispositivoClienteModel mapea campos de cliente_dispositivos', () {
      final dispositivo =
          PerfilMapperData.toDispositivoClienteModel(sampleDispositivoMap);

      expect(dispositivo, isA<DispositivoClienteModel>());
      expect(dispositivo.id, 'dispositivo-1');
      expect(dispositivo.clienteId, 'cliente-1');
      expect(dispositivo.tokenFcm, 'token-fcm-abc');
      expect(dispositivo.plataforma, 'android');
      expect(dispositivo.activo, isTrue);
      expect(dispositivo.esAndroid, isTrue);
      expect(dispositivo.esIOS, isFalse);
      expect(
        dispositivo.createdAt,
        DateTime.parse('2026-06-01T10:00:00.000'),
      );
    });

    test('toDispositivoClienteModels mapea lista batch', () {
      final dispositivos = PerfilMapperData.toDispositivoClienteModels([
        sampleDispositivoMap,
        {
          ...sampleDispositivoMap,
          'id': 'dispositivo-2',
          'plataforma': 'ios',
        },
      ]);

      expect(dispositivos.length, 2);
      expect(dispositivos[0].esAndroid, isTrue);
      expect(dispositivos[1].esIOS, isTrue);
    });

    test('toPerfilClienteModel tolera valores nulos sin lanzar excepciones', () {
      final perfil = PerfilMapperData.toPerfilClienteModel({});

      expect(perfil.id, '');
      expect(perfil.nombres, '');
      expect(perfil.apellidos, '');
      expect(perfil.tipoDocumento, 'DNI');
      expect(perfil.numeroDocumento, '');
      expect(perfil.fechaNacimiento, isNull);
      expect(perfil.telefono, isNull);
      expect(perfil.email, isNull);
      expect(perfil.ingresosEstimados, isNull);
      expect(perfil.estado, 'activo');
      expect(perfil.enListaNegra, isFalse);
    });

    test('toDispositivoClienteModel tolera valores nulos', () {
      final dispositivo = PerfilMapperData.toDispositivoClienteModel({});

      expect(dispositivo.id, '');
      expect(dispositivo.clienteId, '');
      expect(dispositivo.tokenFcm, '');
      expect(dispositivo.plataforma, isNull);
      expect(dispositivo.activo, isTrue);
    });

    test('encodePerfil y decodePerfil preservan mapa remoto', () {
      final encoded = PerfilMapperData.encodePerfil(samplePerfilMap);
      final decoded = PerfilMapperData.decodePerfil(encoded);

      expect(decoded, isNotNull);
      expect(decoded!['id'], 'cliente-1');
      expect(decoded['nombres'], 'Juan');
      expect(decoded['actividad_economica_ciiu'], '4711');
    });

    test('encodePerfil y decodePerfil conservan perfil nulo', () {
      final encoded = PerfilMapperData.encodePerfil(null);
      final decoded = PerfilMapperData.decodePerfil(encoded);

      expect(decoded, isNull);
    });

    test('encodeDispositivos y decodeDispositivos preservan lista', () {
      const dispositivos = [
        {'id': 'dispositivo-1', 'token_fcm': 'token-1'},
        {'id': 'dispositivo-2', 'token_fcm': 'token-2'},
      ];

      final encoded = PerfilMapperData.encodeDispositivos(dispositivos);
      final decoded = PerfilMapperData.decodeDispositivos(encoded);

      expect(decoded.length, 2);
      expect(decoded[0]['id'], 'dispositivo-1');
      expect(decoded[1]['token_fcm'], 'token-2');
    });

    test('decodeDispositivos tolera payload vacío', () {
      final encoded = PerfilMapperData.encodeDispositivos(const []);
      final decoded = PerfilMapperData.decodeDispositivos(encoded);

      expect(decoded, isEmpty);
    });
  });
}
