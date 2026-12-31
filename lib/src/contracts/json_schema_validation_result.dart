import 'json_schema_validation_error.dart';

/// The result of validating a JSON payload against a named schema.
class JsonSchemaValidationResult {
  /// Creates a validation result.
  const JsonSchemaValidationResult(this.errors);

  /// The path-aware failures found in the payload.
  final List<JsonSchemaValidationError> errors;

  /// Whether the payload satisfies the schema.
  bool get isValid => errors.isEmpty;

  /// Converts this result to a machine-readable map.
  Map<String, Object?> toJson() => <String, Object?>{
        'valid': isValid,
        'errors': errors
            .map((JsonSchemaValidationError error) => error.toJson())
            .toList(growable: false),
      };
}
