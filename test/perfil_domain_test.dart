import 'package:flutter_test/flutter_test.dart';

import 'package:app_clientes/features/perfil/domain/models/dispositivo_cliente_model.dart';
import 'package:app_clientes/features/perfil/domain/models/perfil_cliente_model.dart';
import 'package:app_clientes/features/perfil/domain/models/perfil_estado_derivado.dart';
import 'package:app_clientes/features/perfil/domain/models/perfil_result.dart';
import 'package:app_clientes/features/perfil/domain/models/perfil_resumen_model.dart';
import 'package:app_clientes/features/perfil/domain/services/perfil_mapper.dart';

void main() {
  PerfilClienteModel buildPerfil({
    String estado = 'activo',
    bool enListaNegra = false,
    String? telefono,
    String? email,
    String? direccion,
    String? nombreNegocio,
    String? tipoNegocio,
  }) {
    return PerfilClienteModel(
      id: 'cliente-1',
      nombres: 'Juan',
      apellidos: 'Pérez',
      tipoDocumento: 'DNI',
      numeroDocumento: '12345678',
      estado: estado,
      enListaNegra: enListaNegra,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 6, 19),
      telefono: telefono,
      email: email,
      direccion: direccion,
      nombreNegocio: nombreNegocio,
      tipoNegocio: tipoNegocio,
    );
  }

  DispositivoClienteModel buildDispositivo({
    String plataforma = 'android',
    bool activo = true,
  }) {
    return DispositivoClienteModel(
      id: 'disp-1',
      clienteId: 'cliente-1',
      tokenFcm: 'token-fcm',
      plataforma: plataforma,
      activo: activo,
      createdAt: DateTime(2026, 6, 1),
    );
  }

  group('PerfilClienteModel getters', () {
    test('nombreCompleto concatena nombres y apellidos', () {
      final perfil = buildPerfil();

      expect(perfil.nombreCompleto, 'Juan Pérez');
    });

    test('tieneTelefono, tieneEmail y tieneDireccion validan contenido', () {
      final perfilCompleto = buildPerfil(
        telefono: '999888777',
        email: 'juan@correo.com',
        direccion: 'Av. Principal 123',
      );
      final perfilVacio = buildPerfil();

      expect(perfilCompleto.tieneTelefono, isTrue);
      expect(perfilCompleto.tieneEmail, isTrue);
      expect(perfilCompleto.tieneDireccion, isTrue);
      expect(perfilVacio.tieneTelefono, isFalse);
      expect(perfilVacio.tieneEmail, isFalse);
      expect(perfilVacio.tieneDireccion, isFalse);
    });

    test('tieneNegocio refleja nombre o tipo de negocio', () {
      expect(buildPerfil(nombreNegocio: 'Bodega JP').tieneNegocio, isTrue);
      expect(buildPerfil(tipoNegocio: 'Comercio').tieneNegocio, isTrue);
      expect(buildPerfil().tieneNegocio, isFalse);
    });

    test('estaActivo y estaEnListaNegra reflejan estado del registro', () {
      expect(buildPerfil(estado: 'activo').estaActivo, isTrue);
      expect(buildPerfil(estado: 'inactivo').estaActivo, isFalse);
      expect(buildPerfil(enListaNegra: true).estaEnListaNegra, isTrue);
      expect(buildPerfil(enListaNegra: false).estaEnListaNegra, isFalse);
    });
  });

  group('DispositivoClienteModel getters', () {
    test('estaActivo refleja campo activo', () {
      expect(buildDispositivo(activo: true).estaActivo, isTrue);
      expect(buildDispositivo(activo: false).estaActivo, isFalse);
    });

    test('esAndroid y esIOS detectan plataforma', () {
      expect(buildDispositivo(plataforma: 'android').esAndroid, isTrue);
      expect(buildDispositivo(plataforma: 'Android').esAndroid, isTrue);
      expect(buildDispositivo(plataforma: 'ios').esIOS, isTrue);
      expect(buildDispositivo(plataforma: 'web').esAndroid, isFalse);
      expect(buildDispositivo(plataforma: 'web').esIOS, isFalse);
    });
  });

  group('PerfilResumenModel getters', () {
    test('tienePerfil, tieneDispositivos y cantidadDispositivos', () {
      final resumen = PerfilResumenModel(
        perfil: buildPerfil(),
        dispositivos: [
          buildDispositivo(),
          buildDispositivo(plataforma: 'ios'),
        ],
        estado: PerfilEstadoDerivado.actualizado,
      );

      expect(resumen.tienePerfil, isTrue);
      expect(resumen.tieneDispositivos, isTrue);
      expect(resumen.cantidadDispositivos, 2);
    });

    test('sin perfil ni dispositivos deja flags en false', () {
      const resumen = PerfilResumenModel(
        perfil: null,
        dispositivos: [],
        estado: PerfilEstadoDerivado.sinDatos,
      );

      expect(resumen.tienePerfil, isFalse);
      expect(resumen.tieneDispositivos, isFalse);
      expect(resumen.cantidadDispositivos, 0);
    });
  });

  group('PerfilResult', () {
    test('success marca operación exitosa', () {
      final result = PerfilResult.success(
        mensaje: 'Perfil sincronizado correctamente.',
      );

      expect(result.esExitoso, isTrue);
      expect(result.mensaje, 'Perfil sincronizado correctamente.');
      expect(result.estado, PerfilEstadoDerivado.actualizado);
    });

    test('failure marca operación fallida', () {
      final result = PerfilResult.failure(
        mensaje: 'Error al sincronizar perfil.',
      );

      expect(result.esExitoso, isFalse);
      expect(result.estado, PerfilEstadoDerivado.error);
    });
  });

  group('PerfilEstadoDerivado extensiones', () {
    test('esValido incluye actualizado, desactualizado y offline', () {
      expect(PerfilEstadoDerivado.actualizado.esValido, isTrue);
      expect(PerfilEstadoDerivado.desactualizado.esValido, isTrue);
      expect(PerfilEstadoDerivado.offline.esValido, isTrue);
      expect(PerfilEstadoDerivado.sinDatos.esValido, isFalse);
      expect(PerfilEstadoDerivado.error.esValido, isFalse);
    });

    test('requiereSync incluye desactualizado y offline', () {
      expect(PerfilEstadoDerivado.desactualizado.requiereSync, isTrue);
      expect(PerfilEstadoDerivado.offline.requiereSync, isTrue);
      expect(PerfilEstadoDerivado.actualizado.requiereSync, isFalse);
      expect(PerfilEstadoDerivado.sinDatos.requiereSync, isFalse);
    });
  });

  group('PerfilMapper.derivarEstado', () {
    test('prioriza errorSync', () {
      const input = PerfilDerivacionInput(
        online: true,
        tieneDatos: true,
        syncExitosa: true,
        errorSync: true,
      );

      expect(PerfilMapper.derivarEstado(input), PerfilEstadoDerivado.error);
    });

    test('retorna sinDatos cuando no hay información', () {
      const input = PerfilDerivacionInput(
        online: true,
        tieneDatos: false,
        syncExitosa: true,
        errorSync: false,
      );

      expect(PerfilMapper.derivarEstado(input), PerfilEstadoDerivado.sinDatos);
    });

    test('retorna offline sin conexión', () {
      const input = PerfilDerivacionInput(
        online: false,
        tieneDatos: true,
        syncExitosa: false,
        errorSync: false,
      );

      expect(PerfilMapper.derivarEstado(input), PerfilEstadoDerivado.offline);
    });

    test('retorna desactualizado si sync falló', () {
      const input = PerfilDerivacionInput(
        online: true,
        tieneDatos: true,
        syncExitosa: false,
        errorSync: false,
      );

      expect(
        PerfilMapper.derivarEstado(input),
        PerfilEstadoDerivado.desactualizado,
      );
    });

    test('retorna actualizado por defecto', () {
      const input = PerfilDerivacionInput(
        online: true,
        tieneDatos: true,
        syncExitosa: true,
        errorSync: false,
      );

      expect(
        PerfilMapper.derivarEstado(input),
        PerfilEstadoDerivado.actualizado,
      );
    });
  });
}
