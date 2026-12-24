import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khazana_domain/services/bank_brand.dart';
import 'package:khazana_domain/services/card_art.dart';
import 'package:khazana_domain/services/card_look.dart';
import 'package:khazana_domain/services/notification_parser.dart';

import '../../../core/theme/app_theme.dart';
import '../card_look_providers.dart';
import '../home_providers.dart';
import 'card_art.dart';
import 'wallet_stack.dart';

/// Opens the card look editor for one account: which bank, design and colour
/// its wallet card wears. Mirrors the web account form's Card section.
Future<void> showCardLookSheet(
  BuildContext context, {
  required String accountId,
  required String name,
  required WalletKind kind,
}) {
  return showModalBottomSheet<void>(
    context: context,
    // Above the shell's floating tab bar, which would otherwise cover the
    // colours and the Save button.
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) =>
        _CardLookSheet(accountId: accountId, name: name, kind: kind),
  );
}

class _CardLookSheet extends ConsumerStatefulWidget {
  const _CardLookSheet({
    required this.accountId,
    required this.name,
    required this.kind,
  });

  final String accountId;
  final String name;
  final WalletKind kind;

  @override
  ConsumerState<_CardLookSheet> createState() => _CardLookSheetState();
}

class _CardLookSheetState extends ConsumerState<_CardLookSheet> {
  late CardLook _look =
      ref.read(cardLooksProvider)[widget.accountId] ?? const CardLook();

  static final _bankName = {for (final p in defaultBankProfiles) p.id: p.name};

  WalletCardKind get _kind => switch (widget.kind) {
    WalletKind.bank => WalletCardKind.bank,
    WalletKind.cash => WalletCardKind.cash,
    WalletKind.creditCard => WalletCardKind.creditCard,
  };

  void _set({
    String? bank,
    CardArtId? art,
    String? tint,
    bool clearBank = false,
    bool clearArt = false,
    bool clearTint = false,
  }) {
    setState(() {
      _look = CardLook(
        bank: clearBank ? null : bank ?? _look.bank,
        art: clearArt ? null : art ?? _look.art,
        tint: clearTint ? null : tint ?? _look.tint,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final resolved = resolveCardLook(_kind, widget.name, _look);
    final auto = resolveCardLook(
      _kind,
      widget.name,
      CardLook(bank: _look.bank, art: _look.art),
    );
    final guessed = _kind == WalletCardKind.cash
        ? null
        : bankForAccountName(widget.name);
    final banks = kBankBrands.values.toList()
      ..sort(
        (x, y) =>
            (_bankName[x.id] ?? x.short).compareTo(_bankName[y.id] ?? y.short),
      );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Card look', style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 340),
                child: AspectRatio(
                  aspectRatio: 1.586,
                  child: ExcludeSemantics(
                    child: WalletCardFace(
                      data: WalletCardData(
                        id: widget.accountId,
                        name: widget.name,
                        kind: widget.kind,
                        balance: Decimal.zero,
                      ),
                      look: _look,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              key: const Key('card-look-bank'),
              dropdownColor: AppTheme.menuSurface(context),
              initialValue: _look.bank ?? '',
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Bank',
                helperText: "Shows the bank's logo and colour on the card.",
              ),
              items: [
                DropdownMenuItem(
                  value: '',
                  child: Text(
                    'Automatic, from the name '
                    '(${guessed == null ? 'none found' : _bankName[guessed.id] ?? guessed.short})',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const DropdownMenuItem(value: 'none', child: Text('No bank')),
                for (final b in banks)
                  DropdownMenuItem(
                    value: b.id,
                    child: Text(_bankName[b.id] ?? b.short),
                  ),
              ],
              onChanged: (v) => v == null || v.isEmpty
                  ? _set(clearBank: true)
                  : _set(bank: v),
            ),
            const SizedBox(height: 20),
            Text('Design', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.15,
              children: [
                for (final id in CardArtId.values)
                  _DesignTile(
                    art: id,
                    tint: resolved.tint,
                    letter: resolved.bank?.short[0] ?? 'K',
                    selected: resolved.art == id,
                    onTap: () => _set(art: id),
                  ),
              ],
            ),
            if (_look.art != null)
              TextButton(
                onPressed: () => _set(clearArt: true),
                child: const Text('Back to automatic'),
              ),
            const SizedBox(height: 16),
            Text('Colour', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _Swatch(
                  label: auto.bank != null && _kind != WalletCardKind.cash
                      ? 'Bank colour'
                      : 'Automatic',
                  tint: auto.tint,
                  selected: _look.tint == null,
                  onTap: () => _set(clearTint: true),
                ),
                for (final e in kCardTints.entries)
                  _Swatch(
                    label: kCardTintLabels[e.key] ?? e.key,
                    tint: e.value,
                    selected: _look.tint == e.key,
                    onTap: () => _set(tint: e.key),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: const Key('card-look-save'),
                onPressed: () async {
                  await ref
                      .read(cardLooksProvider.notifier)
                      .set(widget.accountId, _look);
                  if (context.mounted) Navigator.pop(context);
                },
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DesignTile extends StatelessWidget {
  const _DesignTile({
    required this.art,
    required this.tint,
    required this.letter,
    required this.selected,
    required this.onTap,
  });

  final CardArtId art;
  final CardTint tint;
  final String letter;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      label: kCardArtLabels[art],
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? scheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(7),
                    child: CardArt(art: art, tint: tint, letter: letter),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  kCardArtLabels[art]!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.label,
    required this.tint,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final CardTint tint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      label: label,
      child: Tooltip(
        message: label,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(tint.a), Color(tint.c)],
              ),
              border: Border.all(
                color: selected ? scheme.primary : scheme.outlineVariant,
                width: selected ? 3 : 1,
              ),
            ),
            child: selected
                ? const Icon(Icons.check, color: Colors.white, size: 18)
                : null,
          ),
        ),
      ),
    );
  }
}
