import 'contract_fingerprint.dart';

/// A generated contract snapshot with an explicit application version.
///
/// The version belongs to the consumer's wire contract, not to the package
/// version. It can be persisted in a release artifact and compared with a
/// later snapshot through [ContractCompatibilityChecker].
class VersionedContract {
  const VersionedContract({
    required this.name,
    required this.version,
    required this.contract,
  });

  /// Stable logical name of the contract, such as `Customer` or `CatalogApi`.
  final String name;

  /// Consumer-owned contract version, such as `2026-12` or `3`.
  final String version;

  /// JSON/OpenAPI-compatible generated contract payload.
  final Map<String, Object?> contract;

  /// Deterministic fingerprint of [contract].
  String get fingerprint => ContractFingerprint.fromJson(contract).value;

  Map<String, Object?> toJson() => <String, Object?>{
        'name': name,
        'version': version,
        'fingerprint': fingerprint,
        'contract': contract,
      };

  factory VersionedContract.fromJson(Map<String, Object?> json) {
    final Object? rawContract = json['contract'];
    if (rawContract is! Map) {
      throw FormatException('Versioned contract must contain a JSON object.');
    }
    return VersionedContract(
      name: json['name'] as String,
      version: json['version'] as String,
      contract: rawContract.map(
        (Object? key, Object? value) => MapEntry(key.toString(), value),
      ),
    );
  }
}
