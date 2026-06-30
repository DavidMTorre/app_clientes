import 'dart:convert';

import '../../../../core/network/core_http_client.dart';

class SolicitudRemoteException implements Exception {
  SolicitudRemoteException(this.statusCode, {this.body});

  final int statusCode;
  final String? body;

  bool get isUnauthorized => statusCode == 401;
}

class SolicitudRemoteDatasource {
  SolicitudRemoteDatasource(this._httpClient);

  final CoreHttpClient _httpClient;

  static const _crearPath = '/solicitudes';
  static const _misSolicitudesPath = '/solicitudes/mias';

  Future<Map<String, dynamic>> crearSolicitud({
    required String accessToken,
    required Map<String, dynamic> body,
  }) async {
    final response = await _httpClient.postJson(
      _crearPath,
      body: body,
      headers: _authHeaders(accessToken),
    );

    if (response.statusCode == 201) {
      final json = response.jsonBody;
      if (json == null) {
        throw SolicitudRemoteException(response.statusCode, body: response.body);
      }
      return json;
    }

    throw SolicitudRemoteException(response.statusCode, body: response.body);
  }

  Future<List<Map<String, dynamic>>> obtenerMisSolicitudes({
    required String accessToken,
  }) async {
    final response = await _httpClient.getJson(
      _misSolicitudesPath,
      headers: _authHeaders(accessToken),
    );

    if (response.statusCode == 200) {
      final json = response.jsonBody;
      if (json == null) {
        return _decodeList(response.body);
      }

      for (final key in ['data', 'solicitudes', 'items', 'results']) {
        final list = json[key];
        if (list is List) {
          return list.whereType<Map<String, dynamic>>().toList(growable: false);
        }
      }

      return _decodeList(response.body);
    }

    throw SolicitudRemoteException(response.statusCode, body: response.body);
  }

  List<Map<String, dynamic>> _decodeList(String body) {
    if (body.isEmpty) {
      return const [];
    }

    final decoded = jsonDecode(body);
    if (decoded is List) {
      return decoded.whereType<Map<String, dynamic>>().toList(growable: false);
    }
    return const [];
  }

  Map<String, String> _authHeaders(String accessToken) {
    return {'Authorization': 'Bearer $accessToken'};
  }
}
