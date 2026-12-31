import 'package:d_rocket_builder/d_rocket_builder.dart';
import 'package:test/test.dart';

void main() {
  test('versioned contract round-trips and exposes its fingerprint', () {
    const VersionedContract original = VersionedContract(
      name: 'Customer',
      version: '3',
      contract: <String, Object?>{
        'type': 'object',
        'properties': <String, Object?>{
          'id': <String, Object?>{'type': 'string'},
        },
      },
    );

    final VersionedContract restored =
        VersionedContract.fromJson(original.toJson());

    expect(restored.name, 'Customer');
    expect(restored.version, '3');
    expect(restored.contract, original.contract);
    expect(restored.fingerprint, original.fingerprint);
    expect(original.toJson()['fingerprint'], original.fingerprint);
  });
}
