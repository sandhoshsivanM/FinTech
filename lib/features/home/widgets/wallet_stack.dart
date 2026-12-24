import '../../../core/help/info_hint.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:khazana_domain/services/bank_brand.dart';

import 'package:khazana_domain/services/card_art.dart';
import 'package:khazana_domain/services/card_look.dart';

import '../../../core/router/app_router.dart';
import '../../../core/utils/money_format.dart';
import '../../reports/providers/dashboard_providers.dart';
import '../home_palette.dart';
import '../home_providers.dart';
import '../card_look_providers.dart';
import 'card_art.dart';

/// "My wallet": a deck of account cards. The front card sits on top with two
/// more fanned out behind it, scaled down. Swipe (or fling) the front card
/// sideways, or tap a dot, to bring another forward. The dots are real buttons,
/// so the deck works without a gesture.
class WalletStack extends ConsumerStatefulWidget {
  const WalletStack({super.key});

  @override
  ConsumerState<WalletStack> createState() => _WalletStackState();
}

class _WalletStackState extends ConsumerState<WalletStack> {
  int _front = 0;
  double _drag = 0;
  bool _dragging = false;

  /// Cards visible behind the front one.
  static const _depth = 2;

  /// Distance, in px, a card must travel before it counts as a swipe.
  static const _swipe = 60.0;

  @override
  Widget build(BuildContext context) {
    final cards = ref.watch(walletCardsProvider);
    final ghost = ref.watch(ghostModeProvider);
    if (cards == null || cards.isEmpty) return const SizedBox.shrink();
    final n = cards.length;
    final front = _front % n;
    final text = Theme.of(context).textTheme;
    final p = HomePalette.of(context);
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final dur = reduce ? Duration.zero : const Duration(milliseconds: 380);

    return HomeGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: InfoHint.titled(
                  Text(
                    'My wallet',
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  'dashboard.myWallet',
                ),
              ),
              TextButton(
                onPressed: () => context.go(Routes.accounts),
                child: const Text('Manage'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          // ISO ID-1 proportions (85.6 x 54 mm). The right margin leaves room
          // for the cards behind to fan out.
          // Capped at a real card's on-screen size: on a wide desktop column
          // an uncapped 1.586 ratio grew the card to fill the whole window.
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Padding(
                padding: const EdgeInsets.only(right: 28),
                child: AspectRatio(
                  aspectRatio: 1.586,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Paint furthest first so the front card ends up on top.
                      for (var d = math.min(_depth, n - 1); d >= 0; d--)
                        _card(cards, (front + d) % n, d, ghost, dur),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (n > 1) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < n; i++)
                  Semantics(
                    button: true,
                    selected: i == front,
                    label: cards[i].name,
                    excludeSemantics: true,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _front = i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 3,
                          vertical: 10,
                        ),
                        child: AnimatedContainer(
                          duration: dur,
                          curve: Curves.easeOutCubic,
                          width: i == front ? 20 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: i == front ? p.blue : p.line,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _card(
    List<WalletCardData> cards,
    int index,
    int depth,
    bool ghost,
    Duration dur,
  ) {
    final n = cards.length;
    final isFront = depth == 0;
    final c = cards[index];
    final dx = depth * 13.0 + (isFront && _dragging ? _drag * 0.8 : 0);
    final scale = 1 - depth * 0.08;
    final face = AnimatedContainer(
      key: ValueKey(c.id),
      duration: _dragging ? Duration.zero : dur,
      curve: Curves.easeOutCubic,
      transformAlignment: Alignment.centerRight,
      transform: Matrix4.translationValues(dx, 0, 0)
        ..scaleByDouble(scale, scale, 1, 1),
      child: AnimatedOpacity(
        duration: dur,
        opacity: 1 - depth * 0.2,
        child: _Face(
          data: c,
          ghost: ghost,
          icon: _kindIcon[c.kind]!,
          label: _kindLabel[c.kind]!,
        ),
      ),
    );
    if (!isFront) {
      return Positioned.fill(
        key: ValueKey(c.id),
        child: ExcludeSemantics(child: face),
      );
    }
    return Positioned.fill(
      key: ValueKey(c.id),
      child: Semantics(
        label: c.name,
        child: GestureDetector(
          onHorizontalDragStart: n > 1
              ? (_) => setState(() => _dragging = true)
              : null,
          onHorizontalDragUpdate: n > 1
              ? (d) => setState(() => _drag += d.delta.dx)
              : null,
          onHorizontalDragEnd: n > 1
              ? (e) {
                  final v = e.primaryVelocity ?? 0;
                  final dir = (_drag < -_swipe || v < -600)
                      ? 1
                      : (_drag > _swipe || v > 600)
                      ? -1
                      : 0;
                  setState(() {
                    _dragging = false;
                    _drag = 0;
                    if (dir != 0) _front = ((_front % n) + dir + n) % n;
                  });
                }
              : null,
          onHorizontalDragCancel: () => setState(() {
            _dragging = false;
            _drag = 0;
          }),
          child: face,
        ),
      ),
    );
  }
}

const _kindIcon = {
  WalletKind.bank: Icons.account_balance_outlined,
  WalletKind.cash: Icons.payments_outlined,
  WalletKind.creditCard: Icons.credit_card,
};
const _kindLabel = {
  WalletKind.bank: 'Bank account',
  WalletKind.cash: 'Cash',
  WalletKind.creditCard: 'Credit card',
};

/// One card face, outside the deck: the account editor's preview.
class WalletCardFace extends StatelessWidget {
  const WalletCardFace({super.key, required this.data, this.look});

  final WalletCardData data;

  /// A look to preview instead of the saved one.
  final CardLook? look;

  @override
  Widget build(BuildContext context) => _Face(
    data: data,
    ghost: false,
    icon: _kindIcon[data.kind]!,
    label: _kindLabel[data.kind]!,
    look: look,
  );
}

class _Face extends ConsumerWidget {
  const _Face({
    required this.data,
    required this.ghost,
    required this.icon,
    required this.label,
    this.look,
  });

  final WalletCardData data;
  final bool ghost;
  final IconData icon;
  final String label;
  final CardLook? look;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kind = switch (data.kind) {
      WalletKind.bank => WalletCardKind.bank,
      WalletKind.cash => WalletCardKind.cash,
      WalletKind.creditCard => WalletCardKind.creditCard,
    };
    // The owner's choices, else worked out: the bank from the name (cash is
    // nobody's bank), the kind's design, the bank's colour.
    final resolved = resolveCardLook(
      kind,
      data.name,
      look ?? ref.watch(cardLooksProvider)[data.id],
    );
    final bank = resolved.bank;
    final tint = resolved.tint;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: Color(tint.c),
        boxShadow: const [
          BoxShadow(
            color: Color(0x99000000),
            blurRadius: 30,
            offset: Offset(0, 18),
            spreadRadius: -16,
          ),
        ],
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        // A faint diagonal sheen, like the lacquer on a real card.
        gradient: const LinearGradient(
          begin: Alignment(-1, -0.6),
          end: Alignment(1, 0.6),
          colors: [Color(0x00FFFFFF), Color(0x14FFFFFF), Color(0x00FFFFFF)],
          stops: [0.38, 0.5, 0.62],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CardArt(
              art: resolved.art,
              tint: tint,
              letter: bank?.short[0] ?? 'K',
            ),
          ),
          // A card is a fixed-size object: its text follows the system text
          // size only up to 1.3×, past which the rows no longer fit its height.
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              data.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Icon(
                                  icon,
                                  size: 12,
                                  color: const Color(0x99FFFFFF),
                                ),
                                const SizedBox(width: 5),
                                // One line, always: wrapping pushed the
                                // balance off the card.
                                Flexible(
                                  child: Text(
                                    data.owed ? 'Outstanding' : label,
                                    maxLines: 1,
                                    softWrap: false,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0x99FFFFFF),
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (bank != null) ...[
                        const SizedBox(width: 10),
                        _BankMark(bank: bank),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    children: [
                      _Chip(),
                      SizedBox(width: 10),
                      RotatedBox(
                        quarterTurns: 1,
                        child: Icon(
                          Icons.wifi,
                          size: 20,
                          color: Color(0xB3FFFFFF),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      ghost ? '••••••' : Money.format(data.balance),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.5,
                        height: 1.1,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Masked on purpose: the vault holds no card numbers.
                  const Text(
                    '•••• •••• ••••',
                    style: TextStyle(
                      color: Color(0x8CFFFFFF),
                      fontSize: 12,
                      letterSpacing: 2.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A bank's logo printed straight on a wallet card, in its own colours, with
/// no white plate: the card copy has the white background around the logo
/// made see-through. The logo is an asset bundled with the app
/// (assets/banks/), never a network fetch. A bank with no bundled logo gets a
/// drawn mark: its initial in a square of the bank's colour. Excluded from semantics:
/// the account name beside it already says which bank it is.
class _BankMark extends StatelessWidget {
  const _BankMark({required this.bank});

  final BankBrand bank;

  @override
  Widget build(BuildContext context) {
    // Sized by area (cardLogoSize), so every bank's logo has the same weight
    // on the card. A fixed size, like the chip: only the text follows the
    // text-size setting.
    final size = bank.hasLogo ? cardLogoSize(bank.id) : null;
    return ExcludeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 120, maxHeight: 26),
        child: size != null
            ? Image.asset(
                bank.cardLogoAsset,
                key: const Key('bank-logo'),
                width: size.width.toDouble(),
                height: size.height.toDouble(),
                fit: BoxFit.contain,
                filterQuality: FilterQuality.medium,
                // A missing file must never break the card: fall back to the mark.
                errorBuilder: (_, _, _) => _BankFallback(bank: bank),
              )
            : _BankFallback(bank: bank),
      ),
    );
  }
}

class _BankFallback extends StatelessWidget {
  const _BankFallback({required this.bank});

  final BankBrand bank;

  @override
  Widget build(BuildContext context) {
    return Row(
      key: const Key('bank-fallback'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Color(bank.color),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            bank.short[0],
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              height: 1,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          bank.short,
          maxLines: 1,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

/// A gold EMV contact chip, drawn rather than imported.
class _Chip extends StatelessWidget {
  const _Chip();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 28,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF2D98C), Color(0xFFC9A24A), Color(0xFFE8CB78)],
        ),
        border: Border.all(color: const Color(0x40000000), width: 0.8),
      ),
      child: CustomPaint(painter: _ChipLines()),
    );
  }
}

class _ChipLines extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = const Color(0x73503710)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;
    canvas
      ..drawLine(
        Offset(0, s.height * 0.33),
        Offset(s.width * 0.3, s.height * 0.33),
        p,
      )
      ..drawLine(
        Offset(0, s.height * 0.66),
        Offset(s.width * 0.3, s.height * 0.66),
        p,
      )
      ..drawLine(
        Offset(s.width * 0.7, s.height * 0.33),
        Offset(s.width, s.height * 0.33),
        p,
      )
      ..drawLine(
        Offset(s.width * 0.7, s.height * 0.66),
        Offset(s.width, s.height * 0.66),
        p,
      )
      ..drawLine(Offset(s.width * 0.3, 0), Offset(s.width * 0.3, s.height), p)
      ..drawLine(Offset(s.width * 0.7, 0), Offset(s.width * 0.7, s.height), p)
      ..drawLine(
        Offset(s.width * 0.3, s.height / 2),
        Offset(s.width * 0.7, s.height / 2),
        p,
      );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
