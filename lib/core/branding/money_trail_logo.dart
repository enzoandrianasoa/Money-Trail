import 'package:material_ui/material_ui.dart';

/// Brand colours sampled from the Money Trail logo.
abstract final class MoneyTrailBrandColors {
  /// Deep navy used for the wallet and banknote outlines.
  static const navy = Color(0xFF0B1F2C);

  /// Emerald green used for the banknote and the arrow chevron.
  static const green = Color(0xFF12A05C);

  /// Darker green used for the dotted trail.
  static const trail = Color(0xFF0E8A50);

  /// Soft mint white used as the logo tile background.
  static const tile = Color(0xFFF7FAFA);

  /// Pale teal border drawn around the logo tile.
  static const tileBorder = Color(0xFFCFE6E4);
}

/// Money Trail logo mark: a wallet holding a banknote with a dotted trail
/// escaping towards the top right.
///
/// The mark is drawn as a resolution-independent vector so it stays crisp in
/// the top app bar as well as on the sign-in screen. Pass [showTile] to include
/// the rounded app-icon tile from the source logo.
class MoneyTrailLogo extends StatelessWidget {
  const MoneyTrailLogo({
    super.key,
    this.size = 48,
    this.showTile = true,
    this.semanticLabel = 'Logo Money Trail',
  });

  /// Width and height of the logo. The mark keeps a 1:1 aspect ratio.
  final double size;

  /// Whether to paint the rounded mint tile behind the mark.
  final bool showTile;

  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: semanticLabel,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _MoneyTrailLogoPainter(showTile: showTile)),
      ),
    );
  }
}

/// Logo and wordmark lockup used in the top app bar.
///
/// The mark is vertically centred against the wordmark and the whole lockup is
/// kept on a single line so it stays aligned with the app bar's content area.
class MoneyTrailBrandLockup extends StatelessWidget {
  const MoneyTrailBrandLockup({
    super.key,
    this.logoSize = 34,
    this.wordmark = 'Money Trail',
  });

  final double logoSize;
  final String wordmark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        MoneyTrailLogo(size: logoSize, semanticLabel: 'Logo $wordmark'),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            wordmark,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

class _MoneyTrailLogoPainter extends CustomPainter {
  const _MoneyTrailLogoPainter({required this.showTile});

  final bool showTile;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    if (side <= 0) return;

    if (showTile) {
      final tile = RRect.fromRectAndRadius(
        Offset.zero & Size.square(side),
        Radius.circular(side * 0.22),
      );
      canvas.drawRRect(tile, Paint()..color = MoneyTrailBrandColors.tile);
      canvas.drawRRect(
        tile.deflate(side * 0.006),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = side * 0.009
          ..color = MoneyTrailBrandColors.tileBorder,
      );
    } else {
      // Zoom into the mark so it fills the canvas without the tile padding.
      const inset = 14.0;
      const crop = 72.0;
      canvas.translate(-inset * side / crop, -inset * side / crop);
      canvas.scale(side / crop);
      _paintMark(canvas);
      return;
    }

    canvas.save();
    canvas.scale(side / 100);
    // Keep generous, even padding inside the tile.
    canvas.translate(4, 4);
    canvas.scale(0.92);
    _paintMark(canvas);
    canvas.restore();
  }

  /// Paints the mark in a 100 x 100 design space.
  void _paintMark(Canvas canvas) {
    final navy = MoneyTrailBrandColors.navy;
    final green = MoneyTrailBrandColors.green;
    final trail = MoneyTrailBrandColors.trail;

    // Wallet body behind the banknote.
    final wallet = RRect.fromLTRBR(20, 43, 81, 81, const Radius.circular(7));
    canvas.drawRRect(wallet, Paint()..color = navy);

    // Open wallet flap rising above the banknote.
    final flap = Path()
      ..moveTo(23, 56)
      ..lineTo(41, 37)
      ..quadraticBezierTo(44.5, 33.5, 48.5, 35.5)
      ..lineTo(54, 39)
      ..lineTo(47, 47)
      ..close();
    canvas.drawPath(flap, Paint()..color = navy);

    // Banknote: navy outline with a green face inset inside it.
    final note = RRect.fromLTRBR(22, 48.5, 77.5, 78, const Radius.circular(4));
    final noteFace = RRect.fromLTRBR(
      26,
      52.5,
      73.5,
      74,
      const Radius.circular(2.4),
    );
    canvas.drawRRect(note, Paint()..color = navy);
    canvas.drawRRect(noteFace, Paint()..color = green);

    // Banknote corner notches.
    canvas.save();
    canvas.clipRRect(noteFace);
    final notchPaint = Paint()..color = navy;
    for (final center in const [
      Offset(22, 48.5),
      Offset(77.5, 48.5),
      Offset(22, 78),
      Offset(77.5, 78),
    ]) {
      canvas.drawCircle(center, 3.4, notchPaint);
    }
    canvas.restore();

    // Coin emblem on the banknote: navy disc with a crisp green ring.
    const coinCenter = Offset(57, 63.5);
    canvas.drawCircle(coinCenter, 8.2, Paint()..color = navy);
    canvas.drawCircle(
      coinCenter,
      4.4,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = green,
    );

    // White ribbon that carries the dotted trail.
    final ribbon = Path()
      ..moveTo(18, 79)
      ..cubicTo(30, 80, 38, 74.5, 44, 66.5)
      ..cubicTo(50, 58, 54, 49.5, 61, 44.5)
      ..cubicTo(62, 43.8, 62.5, 43.4, 63, 43);
    canvas.drawPath(
      ribbon,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = Colors.white,
    );

    // Dotted trail running along the ribbon.
    final dotPaint = Paint()..color = trail;
    for (final metric in ribbon.computeMetrics()) {
      for (double d = 1.5; d < metric.length - 2; d += 4.3) {
        final position = metric.getTangentForOffset(d)?.position;
        if (position != null) {
          canvas.drawCircle(position, 1.35, dotPaint);
        }
      }
    }

    // Green chevron pointing forward, separated from the ribbon tip.
    final chevron = Path()
      ..moveTo(73, 34.5)
      ..lineTo(79, 40.5)
      ..lineTo(73, 46.5);
    canvas.drawPath(
      chevron,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = green,
    );
  }

  @override
  bool shouldRepaint(covariant _MoneyTrailLogoPainter oldDelegate) {
    return oldDelegate.showTile != showTile;
  }
}
