class NotificacionSyncCoordinator {
  final Map<String, Future<dynamic>> _syncsActivas = {};

  Future<T> ejecutarSyncUnica<T>(
    String key,
    Future<T> Function() action,
  ) {
    final syncActiva = _syncsActivas[key];
    if (syncActiva != null) {
      return syncActiva.then((value) => value as T);
    }

    final future = action().whenComplete(() {
      _syncsActivas.remove(key);
    });

    _syncsActivas[key] = future;
    return future;
  }
}
