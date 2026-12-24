import 'transaction.dart';

/// "Anything that says Swiggy is Food": a rule the user wrote, applied to new
/// captures and imports before the learned merchant and the keyword guess.
/// Vault-wide, like categories. Twin of `CategoryRule` in
/// `packages/domain-ts/src/types.ts`.
class CategoryRule {
  const CategoryRule({
    required this.id,
    required this.vaultId,
    required this.pattern,
    required this.categoryId,
    this.appliesTo,
    required this.createdAt,
  });

  final String id;
  final String vaultId;

  /// Words to find, e.g. "swiggy" or "amazon prime".
  final String pattern;
  final String categoryId;

  /// Only for spending or only for income; null means either.
  final TxnType? appliesTo;

  /// Epoch ms.
  final int createdAt;
}
