import 'contract_change.dart';

/// Compatibility result for two generated contract snapshots.
class ContractCompatibilityReport {
  const ContractCompatibilityReport({
    required this.beforeFingerprint,
    required this.afterFingerprint,
    required this.changes,
  });

  final String beforeFingerprint;
  final String afterFingerprint;
  final List<ContractChange> changes;

  bool get isCompatible =>
      changes.every((ContractChange change) => !change.breaking);

  Map<String, Object?> toJson() => <String, Object?>{
        'beforeFingerprint': beforeFingerprint,
        'afterFingerprint': afterFingerprint,
        'compatible': isCompatible,
        'changes':
            changes.map((ContractChange change) => change.toJson()).toList(),
      };
}
