import 'contract_change.dart';
import 'contract_change_kind.dart';
import 'contract_compatibility_report.dart';
import 'contract_fingerprint.dart';

/// Compares generated contract maps and flags changes that require review.
class ContractCompatibilityChecker {
  const ContractCompatibilityChecker();

  ContractCompatibilityReport compare(
    Map<String, Object?> before,
    Map<String, Object?> after,
  ) {
    final List<ContractChange> changes = <ContractChange>[];
    _compareMap(before, after, r'$', changes);
    return ContractCompatibilityReport(
      beforeFingerprint: ContractFingerprint.fromJson(before).value,
      afterFingerprint: ContractFingerprint.fromJson(after).value,
      changes: List<ContractChange>.unmodifiable(changes),
    );
  }

  void _compareMap(
    Map<String, Object?> before,
    Map<String, Object?> after,
    String path,
    List<ContractChange> changes,
  ) {
    for (final MapEntry<String, Object?> entry in before.entries) {
      final String child = '$path.${entry.key}';
      if (!after.containsKey(entry.key)) {
        changes.add(ContractChange(
          kind: ContractChangeKind.removed,
          path: child,
          before: entry.value,
          breaking: _isBreakingRemoval(child),
        ));
        continue;
      }
      final Object? next = after[entry.key];
      if (entry.value is Map<String, Object?> && next is Map<String, Object?>) {
        _compareMap(entry.value! as Map<String, Object?>, next, child, changes);
      } else if (entry.value is List<Object?> && next is List<Object?>) {
        _compareList(entry.value! as List<Object?>, next, child, changes);
      } else if (entry.value.runtimeType != next.runtimeType ||
          entry.value != next) {
        changes.add(ContractChange(
          kind: _kindFor(child, entry.value, next),
          path: child,
          before: entry.value,
          after: next,
          breaking: _isBreakingValue(child, entry.value, next),
        ));
      }
    }
    for (final MapEntry<String, Object?> entry in after.entries) {
      if (before.containsKey(entry.key)) continue;
      changes.add(ContractChange(
        kind: ContractChangeKind.added,
        path: '$path.${entry.key}',
        after: entry.value,
        breaking: false,
      ));
    }
  }

  void _compareList(
    List<Object?> before,
    List<Object?> after,
    String path,
    List<ContractChange> changes,
  ) {
    if (before.length == after.length &&
        before.every((Object? item) => after.contains(item))) {
      return;
    }
    changes.add(ContractChange(
      kind: ContractChangeKind.enumValuesChanged,
      path: path,
      before: before,
      after: after,
      breaking: before.any((Object? item) => !after.contains(item)),
    ));
  }

  ContractChangeKind _kindFor(String path, Object? before, Object? after) {
    if (path.endsWith('.type')) return ContractChangeKind.typeChanged;
    if (path.endsWith('.nullable'))
      return ContractChangeKind.nullabilityChanged;
    if (before is List || after is List)
      return ContractChangeKind.enumValuesChanged;
    return ContractChangeKind.endpointChanged;
  }

  bool _isBreakingRemoval(String path) {
    if (path.contains('.required')) return true;
    return path.contains('.properties.');
  }

  bool _isBreakingValue(String path, Object? before, Object? after) {
    if (path.endsWith('.nullable')) return before == false && after == true;
    if (path.endsWith('.type')) return before != after;
    return false;
  }
}
