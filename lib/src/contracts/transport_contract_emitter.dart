import 'transport_contract_source.dart';

/// Emits the deterministic transport manifest used by generated registries.
String emitTransportContracts(List<TransportContractSource> sources) {
  final List<TransportContractSource> sorted = List<TransportContractSource>.of(
    sources,
  )..sort((TransportContractSource a, TransportContractSource b) {
      final int name = a.name.compareTo(b.name);
      if (name != 0) return name;
      return a.kind.compareTo(b.kind);
    });
  final StringBuffer output = StringBuffer()
    ..writeln('final List<TransportContract> dRocketTransportContracts = ')
    ..writeln('    <TransportContract>[');
  for (final TransportContractSource source in sorted) {
    output
      ..writeln('  TransportContract(')
      ..writeln("    name: ${_quote(source.name)},")
      ..writeln('    kind: TransportContractKind.${source.kind},')
      ..writeln("    version: ${_quote(source.version)},")
      ..writeln('    schema: ${_literal(source.schema)},')
      ..writeln('  ),');
  }
  output
    ..writeln('];')
    ..writeln()
    ..writeln('List<TransportContract> getDrocketTransportContracts() =>')
    ..writeln(
        '    List<TransportContract>.unmodifiable(dRocketTransportContracts);');
  return output.toString();
}

String _quote(String value) =>
    "'${value.replaceAll(r'\', r'\\').replaceAll("'", r"\'")}'";

String _literal(Object? value) {
  if (value == null) return 'null';
  if (value is String) return _quote(value);
  if (value is num || value is bool) return value.toString();
  if (value is List<Object?>) {
    return '<Object?>[${value.map(_literal).join(', ')}]';
  }
  if (value is Map<Object?, Object?>) {
    final List<String> entries = value.entries
        .map((MapEntry<Object?, Object?> entry) =>
            '${_quote(entry.key.toString())}: ${_literal(entry.value)}')
        .toList();
    return '<String, Object?>{${entries.join(', ')}}';
  }
  return _quote(value.toString());
}
