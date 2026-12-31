import 'json_schema_definition.dart';
import 'json_schema_property.dart';

/// Imports JSON Schema 2020-12 object definitions into normalized metadata.
class JsonSchemaImporter {
  /// Creates an importer.
  const JsonSchemaImporter();

  /// Reads `components.schemas` or a titled root schema.
  List<JsonSchemaDefinition> definitions(Map<String, Object?> document) {
    final Object? rawComponents = document['components'];
    final Object? rawSchemas =
        rawComponents is Map ? rawComponents['schemas'] : document['schemas'];
    if (rawSchemas is Map) {
      return List<JsonSchemaDefinition>.unmodifiable(
        rawSchemas.entries
            .where((MapEntry<Object?, Object?> entry) => entry.value is Map)
            .map(
              (MapEntry<Object?, Object?> entry) => _definition(
                '${entry.key}',
                _map(entry.value),
              ),
            ),
      );
    }
    if (document['type'] == 'object' && document['title'] is String) {
      return <JsonSchemaDefinition>[
        _definition(document['title']! as String, document),
      ];
    }
    return const <JsonSchemaDefinition>[];
  }

  JsonSchemaDefinition _definition(String name, Map<Object?, Object?> schema) {
    final Object? rawProperties = schema['properties'];
    final Set<String> required = (schema['required'] is Iterable
            ? (schema['required']! as Iterable).whereType<String>().toSet()
            : <String>{})
        .cast<String>();
    final Map<String, JsonSchemaProperty> properties =
        <String, JsonSchemaProperty>{};
    if (rawProperties is Map) {
      for (final MapEntry<Object?, Object?> entry in rawProperties.entries) {
        if (entry.key is String && entry.value is Map) {
          properties[entry.key! as String] = _property(_map(entry.value));
        }
      }
    }
    return JsonSchemaDefinition(
      name: name,
      properties: Map<String, JsonSchemaProperty>.unmodifiable(properties),
      required: Set<String>.unmodifiable(required),
    );
  }

  JsonSchemaProperty _property(Map<Object?, Object?> schema) {
    final Object? anyOf = schema['anyOf'];
    if (anyOf is Iterable) {
      final List<Map<Object?, Object?>> alternatives =
          anyOf.whereType<Map>().map(_map).toList(growable: false);
      final Map<Object?, Object?> nonNull = alternatives.firstWhere(
        (Map<Object?, Object?> value) => value['type'] != 'null',
        orElse: () => <Object?, Object?>{},
      );
      if (nonNull.isNotEmpty) {
        final JsonSchemaProperty normalized = _property(nonNull);
        return JsonSchemaProperty(
          jsonType: normalized.jsonType,
          nullable: true,
          format: normalized.format,
          enumValues: normalized.enumValues,
          items: normalized.items,
          reference: normalized.reference,
        );
      }
    }
    final Object? rawItems = schema['items'];
    return JsonSchemaProperty(
      jsonType: '${schema['type'] ?? 'object'}',
      nullable: schema['type'] == 'null',
      format: schema['format'] as String?,
      enumValues: schema['enum'] is Iterable
          ? (schema['enum']! as Iterable).whereType<String>().toList()
          : const <String>[],
      items: rawItems is Map ? _property(_map(rawItems)) : null,
      reference: schema['\$ref'] as String?,
    );
  }

  static Map<Object?, Object?> _map(Object? value) =>
      (value as Map).cast<Object?, Object?>();
}
