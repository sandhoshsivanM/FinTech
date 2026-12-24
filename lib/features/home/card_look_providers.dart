import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khazana_domain/services/card_look.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The owner's card looks (bank, design, colour per account).
///
/// Kept in preferences, not the vault: the look is cosmetic, so it needs no
/// migration, sync or encryption, and losing it only brings back the
/// automatic look. See `packages/khazana_domain/lib/services/card_look.dart`.
class CardLooksNotifier extends Notifier<Map<String, CardLook>> {
  static const _key = 'card_looks_v1';

  @override
  Map<String, CardLook> build() {
    _load();
    return const {};
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final looks = parseCardLooks(prefs.getString(_key));
      if (looks.isNotEmpty) state = looks;
    } on Object {
      // An unreadable preference must never stop the cards drawing: the
      // automatic look is a perfectly good answer.
    }
  }

  /// Sets one card's look; an empty look goes back to automatic.
  Future<void> set(String accountId, CardLook look) async {
    state = withCardLook(state, accountId, look);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, encodeCardLooks(state));
    } on Object {
      // The change already shows; failing to remember it is not worth undoing
      // it in front of the user.
    }
  }
}

final cardLooksProvider =
    NotifierProvider<CardLooksNotifier, Map<String, CardLook>>(
      CardLooksNotifier.new,
    );
