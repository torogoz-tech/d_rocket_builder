/// A transport contract collected by the registry builder before emission.
class TransportContractSource {
  /// Creates a collected transport contract.
  const TransportContractSource({
    required this.name,
    required this.kind,
    required this.version,
    required this.schema,
  });

  /// Stable contract name.
  final String name;

  /// Runtime enum member name (`rest`, `sse`, `webSocket` or `sync`).
  final String kind;

  /// Wire contract version.
  final String version;

  /// JSON-compatible schema metadata.
  final Map<String, Object?> schema;
}
