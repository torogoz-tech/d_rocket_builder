import 'openapi_document.dart';
import 'openapi_endpoint.dart';

/// Reads the endpoint surface of an OpenAPI 3.x document.
class OpenApiImporter {
  const OpenApiImporter();

  List<OpenApiEndpoint> endpoints(OpenApiDocument document) {
    final Object? rawPaths = document.value['paths'];
    if (rawPaths is! Map<String, Object?>) return const <OpenApiEndpoint>[];
    final List<OpenApiEndpoint> result = <OpenApiEndpoint>[];
    for (final MapEntry<String, Object?> path in rawPaths.entries) {
      final Object? rawItem = path.value;
      if (rawItem is! Map<String, Object?>) continue;
      for (final MapEntry<String, Object?> operation in rawItem.entries) {
        if (!_methods.contains(operation.key.toLowerCase())) continue;
        final Map<String, Object?> operationValue =
            _asStringObjectMap(operation.value);
        result.add(
          OpenApiEndpoint(
            path: path.key,
            method: operation.key.toUpperCase(),
            operationId: operationValue['operationId'] as String?,
            operation: operationValue,
          ),
        );
      }
    }
    return List<OpenApiEndpoint>.unmodifiable(result);
  }

  Map<String, Object?> _asStringObjectMap(Object? value) {
    if (value is! Map<Object?, Object?>) {
      return const <String, Object?>{};
    }
    return <String, Object?>{
      for (final MapEntry<Object?, Object?> entry in value.entries)
        if (entry.key is String) entry.key! as String: entry.value,
    };
  }
}

const Set<String> _methods = <String>{
  'get',
  'post',
  'put',
  'patch',
  'delete',
  'head',
  'options',
  'trace',
};
