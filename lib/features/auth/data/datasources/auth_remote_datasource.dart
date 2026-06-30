import '../../../../core/network/core_http_client.dart';

abstract final class AuthRemoteKeys {
  static const credencialesInvalidas = '_credenciales_invalidas';
  static const usuarioNoActivo = '_usuario_no_activo';
}

class AuthRemoteNetworkException implements Exception {
  const AuthRemoteNetworkException([this.message]);

  final String? message;
}

class AuthRemoteDatasource {
  AuthRemoteDatasource(this._httpClient);

  final CoreHttpClient _httpClient;

  static const _loginPath = '/auth/cliente/login';

  /// Respuesta exitosa: `access_token`, `cliente_id`, `usuario`.
  /// Errores vía claves [AuthRemoteKeys] o [AuthRemoteNetworkException].
  Future<Map<String, dynamic>?> login({
    required String usuario,
    required String password,
  }) async {
    CoreHttpResponse response;

    try {
      response = await _httpClient.postJson(
        _loginPath,
        body: {
          'usuario': usuario,
          'password': password,
        },
      );
    } on AuthRemoteNetworkException {
      rethrow;
    } catch (_) {
      throw const AuthRemoteNetworkException();
    }

    if (response.statusCode == 200) {
      final body = response.jsonBody;
      if (body == null ||
          body['access_token'] == null ||
          body['cliente_id'] == null ||
          body['usuario'] == null) {
        throw const AuthRemoteNetworkException();
      }

      return {
        'access_token': body['access_token'] as String,
        'cliente_id': body['cliente_id'] as String,
        'usuario': body['usuario'] as String,
        'token_type': body['token_type'] as String? ?? 'bearer',
      };
    }

    if (response.statusCode == 401) {
      return {AuthRemoteKeys.credencialesInvalidas: true};
    }

    if (response.statusCode == 403) {
      return {AuthRemoteKeys.usuarioNoActivo: true};
    }

    throw const AuthRemoteNetworkException();
  }
}
