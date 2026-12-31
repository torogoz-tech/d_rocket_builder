import 'dart:io';

import 'package:test/test.dart';

void main() {
  test('contract verification fixtures are present for release gates', () {
    expect(File('test/fixtures/contract-before.json').existsSync(), isTrue);
    expect(
      File('test/fixtures/contract-after-compatible.json').existsSync(),
      isTrue,
    );
    expect(
      File('test/fixtures/contract-after-breaking.json').existsSync(),
      isTrue,
    );
  });

  test('payload validation CLI is available for release gates', () {
    final File cli = File('tool/validate_json_schema_payload.dart');
    expect(cli.existsSync(), isTrue);
    expect(
      File('test/fixtures/contract-payload-valid.json').existsSync(),
      isTrue,
    );
    expect(cli.readAsStringSync(), contains('JsonSchemaValidator'));
  });

  test('payload validation CLI reports machine-readable success', () async {
    final ProcessResult result = await Process.run(
      Platform.resolvedExecutable,
      <String>[
        'run',
        'tool/validate_json_schema_payload.dart',
        'test/fixtures/contract-schema.json',
        'Account',
        'test/fixtures/contract-payload-valid.json',
      ],
    );

    expect(result.exitCode, 0, reason: result.stderr.toString());
    expect(result.stdout.toString(), contains('"valid": true'));
  });
}
