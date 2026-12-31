import 'contract_change_kind.dart';

/// One machine-readable change detected between contract versions.
class ContractChange {
  const ContractChange({
    required this.kind,
    required this.path,
    required this.breaking,
    this.before,
    this.after,
  });

  final ContractChangeKind kind;
  final String path;
  final bool breaking;
  final Object? before;
  final Object? after;

  Map<String, Object?> toJson() => <String, Object?>{
        'kind': kind.name,
        'path': path,
        'breaking': breaking,
        if (before != null) 'before': before,
        if (after != null) 'after': after,
      };
}
