/// Normalized endpoint metadata read from an OpenAPI document.
class OpenApiEndpoint {
  const OpenApiEndpoint({
    required this.path,
    required this.method,
    required this.operationId,
    this.operation = const <String, Object?>{},
  });

  final String path;
  final String method;
  final String? operationId;

  /// Complete normalized operation data imported from OpenAPI.
  final Map<String, Object?> operation;
}
