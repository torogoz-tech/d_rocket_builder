import 'json_schema_validation_error.dart';
import 'json_schema_validation_result.dart';

/// Validates JSON-compatible values against object schemas in a JSON Schema
/// or OpenAPI document.
class JsonSchemaValidator {
  /// Creates a validator for [document].
  const JsonSchemaValidator(this.document);

  /// JSON Schema or OpenAPI document containing named schemas.
  final Map<String, Object?> document;

  /// Validates [value] against [schemaName].
  JsonSchemaValidationResult validate(
    Object? value, {
    required String schemaName,
  }) {
    final List<JsonSchemaValidationError> errors =
        <JsonSchemaValidationError>[];
    final Object? rawSchema = _schemas[schemaName];
    final Map<Object?, Object?>? schema =
        rawSchema is Map ? rawSchema.cast<Object?, Object?>() : null;
    if (schema == null) {
      errors.add(JsonSchemaValidationError(
        path: r'$',
        code: 'schema_not_found',
        message: 'Schema "$schemaName" was not found.',
      ));
      return JsonSchemaValidationResult(List.unmodifiable(errors));
    }
    _validate(value, schema, r'$', errors);
    return JsonSchemaValidationResult(List.unmodifiable(errors));
  }

  Map<Object?, Object?> get _schemas {
    final Object? components = document['components'];
    final Object? schemas =
        components is Map ? components['schemas'] : document['schemas'];
    if (schemas is Map) return schemas.cast<Object?, Object?>();
    if (document['type'] == 'object' && document['title'] is String) {
      return <Object?, Object?>{document['title']: document};
    }
    return const <Object?, Object?>{};
  }

  void _validate(
    Object? value,
    Map<Object?, Object?> schema,
    String path,
    List<JsonSchemaValidationError> errors,
  ) {
    final Object? reference = schema['\$ref'];
    if (reference is String) {
      final Map<Object?, Object?>? referenced = _resolve(reference);
      if (referenced == null) {
        _error(errors, path, 'schema_reference_not_found',
            'Schema reference "$reference" was not found.');
      } else {
        _validate(value, referenced, path, errors);
      }
      return;
    }

    final Object? anyOf = schema['anyOf'];
    if (anyOf is Iterable) {
      final List<Object?> alternatives = anyOf.toList(growable: false);
      if (value == null &&
          alternatives.any((Object? item) {
            return item is Map && item['type'] == 'null';
          })) {
        return;
      }
      List<JsonSchemaValidationError>? bestCandidate;
      for (final Object? alternative in alternatives) {
        if (alternative is! Map) continue;
        final List<JsonSchemaValidationError> candidate =
            <JsonSchemaValidationError>[];
        _validate(value, alternative.cast<Object?, Object?>(), path, candidate);
        if (candidate.isEmpty) return;
        if (bestCandidate == null || candidate.length < bestCandidate.length) {
          bestCandidate = candidate;
        }
      }
      if (bestCandidate != null) {
        errors.addAll(bestCandidate);
      } else {
        _error(errors, path, 'any_of_failed', 'Value matches none of anyOf.');
      }
      return;
    }

    if (value == null) {
      if (schema['nullable'] == true || schema['type'] == 'null') return;
      _error(errors, path, 'required_value', 'Value must not be null.');
      return;
    }

    final Object? type = schema['type'];
    if (type == 'null') {
      _error(errors, path, 'invalid_type', 'Expected null.');
      return;
    }
    if (type == 'object') {
      _validateObject(value, schema, path, errors);
      return;
    }
    if (type == 'array') {
      _validateArray(value, schema, path, errors);
      return;
    }
    if (!_matchesType(value, type, schema['format'])) {
      _error(errors, path, 'invalid_type', 'Expected ${type ?? 'value'}.');
      return;
    }
    final Object? enumValues = schema['enum'];
    if (enumValues is Iterable && !enumValues.contains(value)) {
      _error(errors, path, 'invalid_enum', 'Value is not in the allowed enum.');
    }
  }

  void _validateObject(
    Object? value,
    Map<Object?, Object?> schema,
    String path,
    List<JsonSchemaValidationError> errors,
  ) {
    if (value is! Map) {
      _error(errors, path, 'invalid_type', 'Expected object.');
      return;
    }
    final Map<Object?, Object?> properties = schema['properties'] is Map
        ? (schema['properties'] as Map).cast<Object?, Object?>()
        : const <Object?, Object?>{};
    final Iterable<Object?> required = schema['required'] is Iterable
        ? schema['required'] as Iterable
        : const <Object?>[];
    for (final Object? name in required) {
      if (name is String && !value.containsKey(name)) {
        _error(errors, '$path.$name', 'missing_required', 'Field is required.');
      }
    }
    for (final MapEntry<Object?, Object?> entry in value.entries) {
      if (entry.key is! String) {
        _error(errors, '$path.${entry.key}', 'invalid_property',
            'Object keys must be strings.');
        continue;
      }
      final String name = entry.key! as String;
      final Object? property = properties[name];
      if (property is! Map) {
        if (schema['additionalProperties'] == false) {
          _error(errors, '$path.$name', 'unknown_property',
              'Property is not declared by the schema.');
        }
        continue;
      }
      _validate(entry.value, property.cast<Object?, Object?>(), '$path.$name',
          errors);
    }
  }

  void _validateArray(
    Object? value,
    Map<Object?, Object?> schema,
    String path,
    List<JsonSchemaValidationError> errors,
  ) {
    if (value is! Iterable) {
      _error(errors, path, 'invalid_type', 'Expected array.');
      return;
    }
    final Object? rawItems = schema['items'];
    if (rawItems is! Map) return;
    var index = 0;
    for (final Object? item in value) {
      _validate(
          item, rawItems.cast<Object?, Object?>(), '$path[$index]', errors);
      index++;
    }
  }

  bool _matchesType(Object? value, Object? type, Object? format) {
    if (type == 'string') {
      if (value is! String) return false;
      if (format == 'uuid') {
        return RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-'
                r'[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$')
            .hasMatch(value);
      }
      if (format == 'date-time') return DateTime.tryParse(value) != null;
      return true;
    }
    if (type == 'number') {
      if (value is num) return true;
      return format == 'decimal' &&
          value is String &&
          RegExp(r'^[-+]?(?:\d+\.?\d*|\.\d+)$').hasMatch(value);
    }
    if (type == 'integer') return value is int;
    if (type == 'boolean') return value is bool;
    if (type == 'object') return value is Map;
    if (type == 'array') return value is Iterable;
    return true;
  }

  Map<Object?, Object?>? _resolve(String reference) {
    const String prefix = '#/components/schemas/';
    if (!reference.startsWith(prefix)) return null;
    final Object? schema = _schemas[reference.substring(prefix.length)];
    return schema is Map ? schema.cast<Object?, Object?>() : null;
  }

  void _error(
    List<JsonSchemaValidationError> errors,
    String path,
    String code,
    String message,
  ) {
    errors.add(
        JsonSchemaValidationError(path: path, code: code, message: message));
  }
}
