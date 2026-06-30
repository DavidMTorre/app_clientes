import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/core_http_client.dart';

final coreHttpClientProvider = Provider<CoreHttpClient>((ref) {
  final client = CoreHttpClient();
  ref.onDispose(client.close);
  return client;
});
