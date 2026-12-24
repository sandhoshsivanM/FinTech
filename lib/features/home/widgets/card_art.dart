import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:khazana_domain/services/card_art.dart';

/// The printed surface of a wallet card: one of eight original designs in the
/// card's colours. Mirrors `packages/screens-ts/src/components/home/CardArt.tsx`.
///
/// The paths are generated once per run (deterministic: a fixed seed, no
/// randomness) and shared by every card. The painter never repaints unless
/// the design or colour changes, and it sits in a RepaintBoundary, so the
/// deck's swipe animation only moves an already drawn layer.
class CardArt extends StatelessWidget {
  const CardArt({
    super.key,
    required this.art,
    required this.tint,
    this.letter = 'K',
  });

  final CardArtId art;
  final CardTint tint;

  /// The large outlined letter of the monogram design.
  final String letter;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _CardArtPainter(art, tint, letter),
        size: Size.infinite,
      ),
    );
  }
}

// The design space is a 342 × 216 card (ISO 1.586 : 1), scaled to cover.
const double _w = 342;
const double _h = 216;

class _Geometry {
  _Geometry._();

  static final _Geometry instance = _Geometry._().._build();

  final Path guiA = Path(), guiB = Path();
  final Path topoMinor = Path(), topoMajor = Path();
  final List<Path> facets = List.generate(5, (_) => Path());
  final Path kolam = Path(), dots = Path();
  final Path waves = Path(), seal = Path();

  static void _polar(
    Path p,
    double cx,
    double cy,
    double Function(double t) r,
    int steps,
  ) {
    for (var i = 0; i <= steps; i++) {
      final t = i / steps * math.pi * 2;
      final rr = r(t);
      final x = cx + rr * math.cos(t), y = cy + rr * math.sin(t);
      if (i == 0) {
        p.moveTo(x, y);
      } else {
        p.lineTo(x, y);
      }
    }
    p.close();
  }

  void _build() {
    // Guilloché: two bands of interlaced rosettes.
    for (var j = 0; j < 16; j++) {
      final s = j.isOdd ? -1 : 1;
      _polar(
        guiA,
        300,
        26,
        (t) => 84 + j * 2.4 + 10 * math.sin(10 * t + s * j * 0.5),
        360,
      );
    }
    for (var j = 0; j < 12; j++) {
      final s = j.isOdd ? -1 : 1;
      _polar(
        guiB,
        30,
        214,
        (t) => 58 + j * 2.2 + 7 * math.sin(8 * t + s * j * 0.6),
        300,
      );
    }
    // Contour: nested wobbling rings; every fourth is an index line.
    for (var k = 0; k < 15; k++) {
      _polar(
        k % 4 == 0 ? topoMajor : topoMinor,
        250,
        150,
        (t) =>
            12 +
            k * 15 +
            8 * math.sin(3 * t + k * 0.6) +
            5 * math.sin(5 * t - k * 0.35) +
            3 * math.cos(7 * t + k * 0.9),
        240,
      );
    }
    // Facets: a jittered grid of triangles in five shades. Same seed and
    // generator as the web (a Park–Miller LCG), so both draw the same card.
    var seed = 11;
    double rnd() {
      seed = (seed * 16807) % 2147483647;
      return seed / 2147483647;
    }

    const cols = 7, rows = 5;
    final pts = <List<Offset>>[];
    for (var r = 0; r < rows; r++) {
      pts.add([]);
      for (var c = 0; c < cols; c++) {
        final edgeX = c == 0 || c == cols - 1, edgeY = r == 0 || r == rows - 1;
        final x =
            -12 + c * (366 / (cols - 1)) + (edgeX ? 0 : (rnd() - 0.5) * 36);
        final y =
            -12 + r * (240 / (rows - 1)) + (edgeY ? 0 : (rnd() - 0.5) * 34);
        pts[r].add(Offset(x, y));
      }
    }
    void tri(Offset p, Offset q, Offset w) {
      final cx = (p.dx + q.dx + w.dx) / 3, cy = (p.dy + q.dy + w.dy) / 3;
      final v = (cx / _w) * 0.55 + (1 - cy / _h) * 0.3 + rnd() * 0.3;
      final i = (v * 4.2).floor().clamp(0, 4);
      facets[i]
        ..moveTo(p.dx, p.dy)
        ..lineTo(q.dx, q.dy)
        ..lineTo(w.dx, w.dy)
        ..close();
    }

    for (var r = 0; r < rows - 1; r++) {
      for (var c = 0; c < cols - 1; c++) {
        final a = pts[r][c],
            b = pts[r][c + 1],
            cc = pts[r + 1][c],
            d = pts[r + 1][c + 1];
        if ((r + c).isOdd) {
          tri(a, b, d);
          tri(a, d, cc);
        } else {
          tri(a, b, cc);
          tri(b, d, cc);
        }
      }
    }
    // Kolam: two families of diagonal lines weaving between a grid of dots.
    const g = 22.0, amp = 4.2, k = math.sqrt1_2;
    for (var cc = -340; cc <= 560; cc += 22) {
      final c0 = cc + 11;
      var first1 = true, first2 = true;
      for (var x = 80; x <= 350; x += 2) {
        final w = amp * math.sin(x * math.pi * 2 / g);
        final px = x + w * k, p1y = x + c0 - w * k, p2y = -x + c0 + w * k;
        if (p1y > -10 && p1y < _h + 10) {
          first1 ? kolam.moveTo(px, p1y) : kolam.lineTo(px, p1y);
          first1 = false;
        }
        if (p2y > -10 && p2y < _h + 10) {
          // A second sub-path per line, so the two families never join.
          if (first2) {
            kolam.moveTo(px, p2y);
          } else {
            kolam.lineTo(px, p2y);
          }
          first2 = false;
        }
      }
    }
    for (var x = 99.0; x < _w; x += g) {
      for (var y = 11.0; y < _h; y += g) {
        dots.addOval(Rect.fromCircle(center: Offset(x, y), radius: 1.6));
      }
    }
    // Banknote: wave lines and a seal.
    for (var i = 0; i < 8; i++) {
      for (var x = 14; x <= 328; x += 3) {
        final y = 150 + i * 4 + 6 * math.sin(x / 17 + i * 0.5);
        x == 14 ? waves.moveTo(x.toDouble(), y) : waves.lineTo(x.toDouble(), y);
      }
    }
    for (final r in [46.0, 33.0, 22.0]) {
      seal.addOval(Rect.fromCircle(center: const Offset(266, 96), radius: r));
    }
    for (var i = 0; i < 72; i++) {
      final t = i / 72 * math.pi * 2;
      seal
        ..moveTo(266 + 35 * math.cos(t), 96 + 35 * math.sin(t))
        ..lineTo(266 + 44 * math.cos(t), 96 + 44 * math.sin(t));
    }
    _polar(seal, 266, 96, (t) => 14 + 5 * math.sin(6 * t), 120);
  }
}

class _CardArtPainter extends CustomPainter {
  _CardArtPainter(this.art, this.tint, this.letter);

  final CardArtId art;
  final CardTint tint;
  final String letter;

  static const _rect = Rect.fromLTWH(0, 0, _w, _h);

  Paint _stroke(int color, double opacity, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..color = Color(color).withValues(alpha: opacity);

  Paint _linear(
    List<int> colors,
    List<double> stops, {
    Alignment begin = Alignment.topLeft,
    Alignment end = Alignment.bottomRight,
  }) => Paint()
    ..shader = LinearGradient(
      begin: begin,
      end: end,
      colors: [for (final c in colors) Color(c)],
      stops: stops,
    ).createShader(_rect);

  @override
  void paint(Canvas canvas, Size size) {
    // Cover: scale the design space to fill, centred, cropping the overflow.
    final s = math.max(size.width / _w, size.height / _h);
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..translate((size.width - _w * s) / 2, (size.height - _h * s) / 2)
      ..scale(s);
    final g = _Geometry.instance;
    final t = tint;
    switch (art) {
      case CardArtId.guilloche:
        canvas
          ..drawRect(_rect, _linear([t.a, t.b, t.c], const [0, 0.55, 1]))
          ..drawPath(g.guiA, _stroke(t.line, 0.24, 0.6))
          ..drawPath(g.guiB, _stroke(t.line, 0.17, 0.6));
      case CardArtId.topo:
        canvas
          ..drawRect(
            _rect,
            Paint()
              ..shader = RadialGradient(
                center: const Alignment(0.5, 0.4),
                radius: 0.9,
                colors: [Color(t.b), Color(t.c)],
              ).createShader(_rect),
          )
          ..drawPath(g.topoMinor, _stroke(t.line, 0.26, 0.8))
          ..drawPath(g.topoMajor, _stroke(t.line, 0.55, 1.2));
      case CardArtId.aurora:
        canvas.drawRect(
          _rect,
          _linear(
            [t.b, t.c],
            const [0, 1],
            begin: const Alignment(-0.3, -1),
            end: const Alignment(0.3, 1),
          ),
        );
        _glow(canvas, const Offset(301, 13), 210, Color(t.a), 1);
        _glow(canvas, const Offset(14, 225), 180, Color(t.glow), 0.63);
        _glow(
          canvas,
          const Offset(212, 168),
          110,
          const Color(0xFFEBCB7C),
          0.28,
        );
      case CardArtId.metal:
        canvas.drawRect(
          _rect,
          _linear(
            [
              mixColor(t.a, 0xFF5A5C63, 0.55),
              mixColor(t.c, 0xFF1C1D21, 0.5),
              mixColor(t.b, 0xFF2F3136, 0.55),
              mixColor(t.c, 0xFF121316, 0.6),
            ],
            const [0, 0.42, 0.68, 1],
          ),
        );
        // Brushed grain: a hairline every 3 px.
        final hair = Paint()
          ..color = const Color(0x09FFFFFF)
          ..strokeWidth = 1;
        for (var x = 0.5; x < _w; x += 3) {
          canvas.drawLine(Offset(x, 0), Offset(x, _h), hair);
        }
        canvas.drawRect(
          _rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment(-1, -0.7),
              end: Alignment(1, 0.7),
              colors: [
                Color(0x00FFFFFF),
                Color(0x29FFFFFF),
                Color(0x05FFFFFF),
                Color(0x00FFFFFF),
              ],
              stops: [0.3, 0.46, 0.56, 0.66],
            ).createShader(_rect),
        );
      case CardArtId.facets:
        final shades = [
          mixColor(t.c, 0xFF000000, 0.2),
          t.c,
          mixColor(t.c, t.b, 0.6),
          t.b,
          t.a,
        ];
        final edge = _stroke(0xFFFFFFFF, 0.05, 0.6);
        for (var i = 0; i < 5; i++) {
          canvas
            ..drawPath(g.facets[i], Paint()..color = Color(shades[i]))
            ..drawPath(g.facets[i], edge);
        }
      case CardArtId.kolam:
        canvas
          ..drawRect(_rect, _linear([t.b, t.c], const [0, 1]))
          // Fade the pattern in from the right: draw it, then mask it.
          ..saveLayer(_rect, Paint())
          ..drawPath(
            g.kolam,
            _stroke(t.line, 0.5, 1.1)..strokeCap = StrokeCap.round,
          )
          ..drawPath(
            g.dots,
            Paint()..color = Color(t.line).withValues(alpha: 0.7),
          )
          ..drawRect(
            _rect,
            Paint()
              ..blendMode = BlendMode.dstIn
              ..shader = const LinearGradient(
                colors: [Color(0x00FFFFFF), Color(0xFFFFFFFF)],
                stops: [0.28, 0.72],
              ).createShader(_rect),
          )
          ..restore();
      case CardArtId.monogram:
        canvas.drawRect(_rect, Paint()..color = Color(t.c));
        _glow(canvas, const Offset(70, 186), 120, Color(t.glow), 0.5);
        _glow(canvas, const Offset(290, 30), 110, Color(t.a), 0.85);
        canvas.drawRect(_rect, Paint()..color = const Color(0x0DFFFFFF));
        final tp = TextPainter(
          text: TextSpan(
            text: letter,
            style: TextStyle(
              fontSize: 230,
              fontWeight: FontWeight.w700,
              height: 1,
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 1.2
                ..color = const Color(0x38FFFFFF),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(_w * 0.92 - tp.width, -_h * 0.14));
      case CardArtId.note:
        canvas
          ..drawRect(
            _rect,
            _linear(
              [t.a, t.b, mixColor(t.c, 0xFF3A3420, 0.5)],
              const [0, 0.6, 1],
            ),
          )
          ..drawRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(8, 8, 326, 200),
              const Radius.circular(14),
            ),
            _stroke(t.line, 0.38, 1),
          );
        _dashedRRect(
          canvas,
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(13, 13, 316, 190),
            const Radius.circular(11),
          ),
          _stroke(t.line, 0.22, 0.8),
        );
        canvas
          ..drawPath(g.waves, _stroke(t.line, 0.2, 0.7))
          ..drawPath(g.seal, _stroke(t.line, 0.32, 0.8));
    }
    canvas.restore();
  }

  /// A soft pool of light: a radial fade from [color] at [opacity] to clear.
  void _glow(Canvas canvas, Offset c, double r, Color color, double opacity) {
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: opacity),
            color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
  }

  void _dashedRRect(Canvas canvas, RRect rr, Paint paint) {
    final path = Path()..addRRect(rr);
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 4) {
        canvas.drawPath(m.extractPath(d, math.min(d + 1.5, m.length)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_CardArtPainter old) =>
      old.art != art || old.tint != tint || old.letter != letter;
}
