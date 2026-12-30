import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String _envBase = String.fromEnvironment('API_BASE_URL');
  static const String _envHost = String.fromEnvironment('API_HOST', defaultValue: '10.0.2.2');
  static const String _envScheme = String.fromEnvironment('API_SCHEME', defaultValue: 'http');

static String get baseUrl {
  if (_envBase.isNotEmpty) return _envBase;
  // Default ke backend yang sudah di-deploy (Cloudflare tunnel).
  // Override via --dart-define=API_BASE_URL=... untuk dev lokal.
  return 'https://petite-min-angel-updates.trycloudflare.com';
}

  static Uri uri(String path, [Map<String, dynamic>? query]) {
    final normalized = path.startsWith('/') ? path : '/$path';
    final qp = <String, String>{};
    query?.forEach((k, v) {
      if (v == null) return;
      if (v is Iterable) {
        qp[k] = v.join(',');
      } else {
        qp[k] = '$v';
      }
    });
    return Uri.parse('$baseUrl$normalized').replace(queryParameters: qp.isEmpty ? null : qp);
  }
}
