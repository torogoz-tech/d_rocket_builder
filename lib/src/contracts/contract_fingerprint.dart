import 'dart:convert';

/// Deterministic fingerprint for a generated JSON/OpenAPI contract.
class ContractFingerprint {
  const ContractFingerprint({required this.canonicalJson, required this.value});

  factory ContractFingerprint.fromJson(Map<String, Object?> contract) {
    final String canonical = _canonicalize(contract);
    return ContractFingerprint(
      canonicalJson: canonical,
      value: _fnv1a(canonical),
    );
  }

  final String canonicalJson;
  final String value;

  Map<String, Object?> toJson() => <String, Object?>{
        'fingerprint': value,
        'contract': jsonDecode(canonicalJson),
      };

  static String _canonicalize(Object? value) {
    if (value is Map<Object?, Object?>) {
      final List<String> keys =
          value.keys.map((Object? key) => key.toString()).toList()..sort();
      return '{${keys.map((String key) => '${jsonEncode(key)}:${_canonicalize(value[key])}').join(',')}}';
    }
    if (value is List<Object?>) {
      return '[${value.map(_canonicalize).join(',')}]';
    }
    return jsonEncode(value);
  }

  static String _fnv1a(String value) {
    int hash = 0x811c9dc5;
    for (final int unit in utf8.encode(value)) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }
}
