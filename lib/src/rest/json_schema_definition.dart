import 'json_schema_property.dart';

/// A normalized JSON Schema object definition.
class JsonSchemaDefinition {
  /// Creates a normalized object definition.
  const JsonSchemaDefinition({
    required this.name,
    required this.properties,
    this.required = const <String>{},
  });

  /// Schema title or component name.
  final String name;

  /// Properties keyed by their wire name.
  final Map<String, JsonSchemaProperty> properties;

  /// Names that are required by the schema.
  final Set<String> required;
}
