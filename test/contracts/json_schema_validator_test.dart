import 'package:d_rocket_builder/d_rocket_builder.dart';
import 'package:test/test.dart';

void main() {
  const Map<String, Object?> document = <String, Object?>{
    'components': <String, Object?>{
      'schemas': <String, Object?>{
        'Account': <String, Object?>{
          'type': 'object',
          'additionalProperties': false,
          'required': <String>['id', 'status', 'createdAt', 'balance'],
          'properties': <String, Object?>{
            'id': <String, Object?>{'type': 'string', 'format': 'uuid'},
            'status': <String, Object?>{
              'type': 'string',
              'enum': <String>['active', 'blocked'],
            },
            'createdAt': <String, Object?>{
              'type': 'string',
              'format': 'date-time',
            },
            'balance': <String, Object?>{
              'type': 'number',
              'format': 'decimal',
            },
            'tags': <String, Object?>{
              'type': 'array',
              'items': <String, Object?>{'type': 'string'},
            },
            'profile': <String, Object?>{
              'anyOf': <Object?>[
                <String, Object?>{
                  '\$ref': '#/components/schemas/Profile',
                },
                <String, Object?>{'type': 'null'},
              ],
            },
          },
        },
        'Profile': <String, Object?>{
          'type': 'object',
          'required': <String>['displayName'],
          'properties': <String, Object?>{
            'displayName': <String, Object?>{'type': 'string'},
          },
        },
      },
    },
  };

  test('validates required, format, enum, decimal, arrays and references', () {
    final JsonSchemaValidationResult result = const JsonSchemaValidator(
      document,
    ).validate(<String, Object?>{
      'id': '550e8400-e29b-41d4-a716-446655440000',
      'status': 'active',
      'createdAt': '2026-12-09T10:30:00Z',
      'balance': 12.50,
      'tags': <String>['priority'],
      'profile': <String, Object?>{'displayName': 'Ada'},
    }, schemaName: 'Account');

    expect(result.isValid, isTrue);
    expect(result.errors, isEmpty);
  });

  test('reports stable paths for invalid payloads', () {
    final JsonSchemaValidationResult result = const JsonSchemaValidator(
      document,
    ).validate(<String, Object?>{
      'id': 'not-an-uuid',
      'status': 'unknown',
      'createdAt': 'not-a-date',
      'balance': 'not-a-decimal',
      'tags': <Object?>['ok', 4],
      'profile': <String, Object?>{},
      'unexpected': true,
    }, schemaName: 'Account');

    expect(result.isValid, isFalse);
    expect(
      result.errors.map((JsonSchemaValidationError error) => error.path),
      containsAll(<String>[
        r'$.id',
        r'$.status',
        r'$.createdAt',
        r'$.balance',
        r'$.tags[1]',
        r'$.profile.displayName',
        r'$.unexpected',
      ]),
    );
  });

  test('accepts nullable references and scalar decimal strings', () {
    final JsonSchemaValidationResult result = const JsonSchemaValidator(
      document,
    ).validate(<String, Object?>{
      'id': '550e8400-e29b-41d4-a716-446655440000',
      'status': 'blocked',
      'createdAt': '2026-12-09T10:30:00Z',
      'balance': '12.50',
      'profile': null,
    }, schemaName: 'Account');

    expect(result.isValid, isTrue);
  });
}
