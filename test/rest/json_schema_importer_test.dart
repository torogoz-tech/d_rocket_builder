import 'package:test/test.dart';

import 'package:d_rocket_builder/src/rest/json_schema_definition.dart';
import 'package:d_rocket_builder/src/rest/json_schema_importer.dart';

void main() {
  test('imports object schemas with nullable fields, formats and enums', () {
    final List<JsonSchemaDefinition> definitions =
        const JsonSchemaImporter().definitions(<String, Object?>{
      '\$schema': 'https://json-schema.org/draft/2020-12/schema',
      'components': <String, Object?>{
        'schemas': <String, Object?>{
          'Account': <String, Object?>{
            'type': 'object',
            'required': <String>['id', 'status'],
            'properties': <String, Object?>{
              'id': <String, Object?>{'type': 'string', 'format': 'uuid'},
              'status': <String, Object?>{
                'type': 'string',
                'enum': <String>['active', 'blocked'],
              },
              'nickname': <String, Object?>{
                'anyOf': <Object?>[
                  <String, Object?>{'type': 'string'},
                  <String, Object?>{'type': 'null'},
                ],
              },
              'tags': <String, Object?>{
                'type': 'array',
                'items': <String, Object?>{'type': 'string'},
              },
            },
          },
        },
      },
    });

    expect(definitions, hasLength(1));
    final JsonSchemaDefinition account = definitions.single;
    expect(account.name, 'Account');
    expect(account.required, containsAll(<String>['id', 'status']));
    expect(account.properties['id']!.format, 'uuid');
    expect(account.properties['id']!.nullable, isFalse);
    expect(account.properties['status']!.enumValues,
        <String>['active', 'blocked']);
    expect(account.properties['nickname']!.nullable, isTrue);
    expect(account.properties['tags']!.items!.jsonType, 'string');
  });

  test('accepts a top-level object schema as one definition', () {
    final List<JsonSchemaDefinition> definitions =
        const JsonSchemaImporter().definitions(<String, Object?>{
      'title': 'Profile',
      'type': 'object',
      'properties': <String, Object?>{
        'name': <String, Object?>{'type': 'string'},
      },
    });

    expect(definitions.single.name, 'Profile');
    expect(definitions.single.properties.keys, contains('name'));
  });

  test('preserves property references', () {
    final List<JsonSchemaDefinition> definitions =
        const JsonSchemaImporter().definitions(<String, Object?>{
      'components': <String, Object?>{
        'schemas': <String, Object?>{
          'Envelope': <String, Object?>{
            'type': 'object',
            'properties': <String, Object?>{
              'data': <String, Object?>{
                '\$ref': '#/components/schemas/Account',
              },
            },
          },
        },
      },
    });

    expect(
      definitions.single.properties['data']!.reference,
      '#/components/schemas/Account',
    );
  });
}
