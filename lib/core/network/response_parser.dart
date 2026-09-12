import 'package:vyra/core/error/exceptions.dart';
import 'package:vyra/core/helpers/json_parser.dart';

class ResponseParser {
  ResponseParser._();

  static Map<String, dynamic> object(dynamic data) {
    try {
      return JsonParser.parseObject(data);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const ParsingException('Failed to parse response object');
    }
  }

  static List<Map<String, dynamic>> objectList(dynamic data) {
    try {
      return JsonParser.parseArray(data)
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    } on AppException {
      rethrow;
    } catch (_) {
      throw const ParsingException('Failed to parse response list');
    }
  }

  static List<String> stringList(dynamic data) {
    try {
      return JsonParser.parseArray(
        data,
      ).map(JsonParser.asString).where((value) => value.isNotEmpty).toList();
    } on AppException {
      rethrow;
    } catch (_) {
      throw const ParsingException('Failed to parse string list');
    }
  }
}
