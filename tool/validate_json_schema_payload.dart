import 'dart:convert';
import 'dart:io';

import 'package:d_rocket_builder/d_rocket_builder.dart';

Future<void> main(List<String> arguments) async {
  if (arguments.length != 3) {
    stderr.writeln(
      'Usage: dart run tool/validate_json_schema_payload.dart '
      '<schema.json> <schema-name> <payload.json>',
    );
    exitCode = 64;
    return;
  }

  final Map<String, Object?> schema = await _read(arguments[0]);
  final Object? payload = await _readValue(arguments[2]);
  final JsonSchemaValidationResult result =
      JsonSchemaValidator(schema).validate(payload, schemaName: arguments[1]);
  stdout.writeln(const JsonEncoder.withIndent('  ').convert(result.toJson()));
  if (!result.isValid) exitCode = 1;
}

Future<Object?> _readValue(String path) async {
  return jsonDecode(await File(path).readAsString());
}

Future<Map<String, Object?>> _read(String path) async {
  final Object? value = await _readValue(path);
  if (value is! Map) {
    throw FormatException('$path must contain a JSON object');
  }
  return value.cast<String, Object?>();
}
