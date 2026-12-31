/// A normalized JSON Schema property.
class JsonSchemaProperty {
  /// Creates a normalized property.
  const JsonSchemaProperty({
    required this.jsonType,
    this.nullable = false,
    this.format,
    this.enumValues = const <String>[],
    this.items,
    this.reference,
  });

  /// JSON primitive/container type.
  final String jsonType;

  /// Whether the schema permits JSON null.
  final bool nullable;

  /// Optional JSON Schema format.
  final String? format;

  /// String enum values, when present.
  final List<String> enumValues;

  /// Array item schema, when this is an array.
  final JsonSchemaProperty? items;

  /// `$ref`, when the property points at another definition.
  final String? reference;
}
