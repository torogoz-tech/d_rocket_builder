import 'package:d_rocket_builder/d_rocket_builder.dart';
import 'package:test/test.dart';

void main() {
  test('fingerprint is stable regardless of map key order', () {
    final ContractFingerprint first = ContractFingerprint.fromJson(
      <String, Object?>{
        'type': 'object',
        'properties': <String, Object?>{'id': 'string'}
      },
    );
    final ContractFingerprint second = ContractFingerprint.fromJson(
      <String, Object?>{
        'properties': <String, Object?>{'id': 'string'},
        'type': 'object'
      },
    );
    expect(first.value, second.value);
  });

  test('reports removed required fields as breaking', () {
    final ContractCompatibilityReport report =
        const ContractCompatibilityChecker().compare(
      <String, Object?>{
        'properties': <String, Object?>{
          'id': <String, Object?>{'type': 'string'},
        },
        'required': <Object?>['id'],
      },
      <String, Object?>{'properties': <String, Object?>{}},
    );

    expect(report.isCompatible, isFalse);
    expect(
        report.changes.any((ContractChange change) => change.breaking), isTrue);
    expect(report.toJson()['compatible'], isFalse);
  });

  test('allows additive optional fields', () {
    final ContractCompatibilityReport report =
        const ContractCompatibilityChecker().compare(
      <String, Object?>{'properties': <String, Object?>{}},
      <String, Object?>{
        'properties': <String, Object?>{
          'displayName': <String, Object?>{'type': 'string'},
        },
      },
    );
    expect(report.isCompatible, isTrue);
  });
}
