/// Classification of a difference between two generated contracts.
enum ContractChangeKind {
  added,
  removed,
  typeChanged,
  nullabilityChanged,
  enumValuesChanged,
  endpointChanged,
}
