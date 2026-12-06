/// Pure-Dart spending/income category entity (PRD §7 budgets reference categories).
class Category {
  const Category({
    required this.id,
    required this.vaultId,
    required this.name,
    this.iconCodepoint,
    this.kind,
  });

  final String id;
  final String vaultId;
  final String name;
  final int? iconCodepoint;

  /// Stored need / want / save key; see `categoryKind` for the effective one.
  final String? kind;

  Category copyWith({String? kind, bool clearKind = false}) => Category(
        id: id,
        vaultId: vaultId,
        name: name,
        iconCodepoint: iconCodepoint,
        kind: clearKind ? null : (kind ?? this.kind),
      );
}
