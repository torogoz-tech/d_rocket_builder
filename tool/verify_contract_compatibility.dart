import 'dart:convert';
import 'dart:io';

import 'package:d_rocket_builder/d_rocket_builder.dart';

Future<void> main(List<String> arguments) async {
  if (arguments.length != 2) {
    stderr.writeln(
      'Usage: dart run tool/verify_contract_compatibility.dart '
      '<before.json> <after.json>',
    );
    exitCode = 64;
    return;
  }
  final Map<String, Object?> before = await _read(arguments[0]);
  final Map<String, Object?> after = await _read(arguments[1]);
  final ContractCompatibilityReport report =
      const ContractCompatibilityChecker().compare(before, after);
  stdout.writeln(const JsonEncoder.withIndent('  ').convert(report.toJson()));
  if (!report.isCompatible) exitCode = 1;
}

Future<Map<String, Object?>> _read(String path) async {
  final Object? value = jsonDecode(await File(path).readAsString());
  if (value is! Map) throw FormatException('$path must contain a JSON object');
  return value.cast<String, Object?>();
}
