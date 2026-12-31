/// One path-aware JSON Schema validation failure.
class JsonSchemaValidationError {
  /// Creates a validation error.
  const JsonSchemaValidationError({
    required this.path,
    required this.code,
    required this.message,
  });

  /// JSON path of the invalid value.
  final String path;

  /// Stable machine-readable error code.
  final String code;

  /// Human-readable explanation.
  final String message;

  /// Converts this error to a machine-readable map.
  Map<String, Object?> toJson() => <String, Object?>{
        'path': path,
        'code': code,
        'message': message,
      };
}
