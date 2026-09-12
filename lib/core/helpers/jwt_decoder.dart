import 'dart:convert';

import 'package:vyra/core/helpers/json_parser.dart';

class JwtDecoder {
  JwtDecoder._();

  static Map<String, dynamic>? decodePayload(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return null;

      final normalized = base64Url.normalize(parts[1]);
      final decoded = utf8.decode(base64Url.decode(normalized));
      return JsonParser.asMap(jsonDecode(decoded));
    } catch (_) {
      return null;
    }
  }

  static int? readUserId(String token) {
    final payload = decodePayload(token);
    if (payload == null) return null;

    final user = payload['user'];
    if (user is Map) {
      final id = JsonParser.asIntOrNull(user['id']);
      if (id != null) return id;
    }

    return JsonParser.asIntOrNull(payload['sub']) ??
        JsonParser.asIntOrNull(payload['userId']);
  }
}
