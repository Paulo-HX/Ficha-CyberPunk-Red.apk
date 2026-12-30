import 'package:flutter/material.dart';

import '../../domain/map_skin.dart';

/// Emblema vetorial exclusivo de cada skin (sem logos, marcas ou textos protegidos),
/// desenhado em Canvas com fundo transparente para o módulo Flutter.
class MapSkinEmblem extends StatelessWidget {
  const MapSkinEmblem({
    required this.layout,
    this.size = 44,
    super.key,
  });

  final MapPreviewLayout layout;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MapSkinEmblemPainter(layout: layout),
      ),
    );
  }
}

class _MapSkinEmblemPainter extends CustomPainter {
  const _MapSkinEmblemPainter({required this.layout});

  final MapPreviewLayout layout;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 128.0, size.height / 128.0);

    switch (layout) {
      case MapPreviewLayout.sunsetCauseway:
        _paintSunsetCauseway(canvas);
      case MapPreviewLayout.slateHarbor:
        _paintSlateHarbor(canvas);
      case MapPreviewLayout.obsidianGrid:
        _paintObsidianGrid(canvas);
      case MapPreviewLayout.azureKeys:
        _paintAzureKeys(canvas);
      case MapPreviewLayout.frontierLedger:
        _paintFrontierLedger(canvas);
      case MapPreviewLayout.phosphorWastes:
        _paintPhosphorWastes(canvas);
      case MapPreviewLayout.midnightDrift:
        _paintMidnightDrift(canvas);
      case MapPreviewLayout.amberPursuit:
        _paintAmberPursuit(canvas);
      case MapPreviewLayout.classic:
        _paintClassicBadge(canvas);
    }

    canvas.restore();
  }

  void _paintSunsetCauseway(Canvas canvas) {
    final rr = RRect.fromRectAndRadius(
      const Rect.fromLTWH(10, 10, 108, 108),
      const Radius.circular(28),
    );
    canvas.save();
    canvas.clipRRect(rr);
    canvas.drawRect(
      const Rect.fromLTWH(10, 10, 108, 108),
      Paint()..color = const Color(0xFF7AC2F2),
    );
    canvas.drawRect(
      const Rect.fromLTWH(10, 10, 28, 108),
      Paint()..color = const Color(0xFF9B9C9B),
    );
    final blockOutlinePaint = Paint()
      ..color = const Color(0xFF9B9C9B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    const blockA = Rect.fromLTWH(16, 24, 14, 18);
    const blockB = Rect.fromLTWH(16, 82, 15, 20);
    canvas.drawRect(blockA, Paint()..color = const Color(0xFFFFFFFF));
    canvas.drawRect(blockA, blockOutlinePaint);
    canvas.drawRect(blockB, Paint()..color = const Color(0xFFFFFFFF));
    canvas.drawRect(blockB, blockOutlinePaint);
    canvas.drawOval(
      const Rect.fromLTWH(40, 51, 36, 26),
      Paint()..color = const Color(0xFFCBC579),
    );
    canvas.drawOval(
      const Rect.fromLTWH(44, 54, 29, 20),
      Paint()..color = const Color(0xFF6B8641),
    );
    canvas.drawOval(
      const Rect.fromLTWH(49, 57, 13, 10),
      Paint()..color = const Color(0xFF5B7336),
    );
    canvas.drawOval(
      const Rect.fromLTWH(61, 63, 9, 8),
      Paint()..color = const Color(0xFF5B7336),
    );
    canvas.drawLine(
      const Offset(10, 64),
      const Offset(118, 64),
      Paint()
        ..color = const Color(0xFF9B9C9B)
        ..strokeWidth = 8,
    );
    canvas.drawLine(
      const Offset(10, 64),
      const Offset(118, 64),
      Paint()
        ..color = const Color(0xFF090B09)
        ..strokeWidth = 5.2,
    );
    final arc = Path()
      ..moveTo(95, 10)
      ..quadraticBezierTo(114, 64, 95, 118);
    canvas.drawPath(
      arc,
      Paint()
        ..color = const Color(0xFFCBC579)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14,
    );
    canvas.drawPath(
      arc,
      Paint()
        ..color = const Color(0xFF090B09)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5,
    );
    canvas.drawCircle(
      const Offset(58, 64),
      4.8,
      Paint()..color = const Color(0xFFD92F8B),
    );
    canvas.restore();
    canvas.drawRRect(
      rr,
      Paint()
        ..color = const Color(0xFF090B09)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }

  void _paintSlateHarbor(Canvas canvas) {
    final hex = Path()
      ..moveTo(64, 8)
      ..lineTo(114, 36)
      ..lineTo(114, 92)
      ..lineTo(64, 120)
      ..lineTo(14, 92)
      ..lineTo(14, 36)
      ..close();
    canvas.save();
    canvas.clipPath(hex);
    canvas.drawRect(
      const Rect.fromLTWH(10, 8, 108, 114),
      Paint()..color = const Color(0xFF5B7A8C),
    );
    final island = Path()
      ..moveTo(48, 18)
      ..lineTo(82, 22)
      ..lineTo(86, 104)
      ..lineTo(42, 106)
      ..close();
    canvas.drawPath(island, Paint()..color = const Color(0xFF1E2424));
    canvas.drawRect(
      const Rect.fromLTWH(55, 42, 16, 22),
      Paint()..color = const Color(0xFF2D3538),
    );
    canvas.drawRect(
      const Rect.fromLTWH(10, 34, 22, 58),
      Paint()..color = const Color(0xFF1E2424),
    );
    canvas.drawRect(
      const Rect.fromLTWH(98, 30, 20, 68),
      Paint()..color = const Color(0xFF1E2424),
    );
    canvas.drawLine(
      const Offset(12, 64),
      const Offset(116, 64),
      Paint()
        ..color = const Color(0xFF898E91)
        ..strokeWidth = 5.5,
    );
    canvas.drawLine(
      const Offset(38, 40),
      const Offset(38, 80),
      Paint()
        ..color = const Color(0xFF9CA2A8)
        ..strokeWidth = 4,
    );
    canvas.drawLine(
      const Offset(90, 40),
      const Offset(90, 80),
      Paint()
        ..color = const Color(0xFF9CA2A8)
        ..strokeWidth = 4,
    );
    canvas.drawCircle(
      const Offset(64, 64),
      4.5,
      Paint()..color = const Color(0xFFE03131),
    );
    canvas.restore();
    canvas.drawPath(
      hex,
      Paint()
        ..color = const Color(0xFF1E2424)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
  }

  void _paintObsidianGrid(Canvas canvas) {
    final diamond = Path()
      ..moveTo(64, 8)
      ..lineTo(120, 64)
      ..lineTo(64, 120)
      ..lineTo(8, 64)
      ..close();
    canvas.save();
    canvas.clipPath(diamond);
    canvas.drawRect(
      const Rect.fromLTWH(8, 8, 112, 112),
      Paint()..color = const Color(0xFF394A52),
    );
    final ridge = Path()
      ..moveTo(8, 66)
      ..lineTo(36, 38)
      ..lineTo(52, 50)
      ..lineTo(68, 28)
      ..lineTo(92, 52)
      ..lineTo(120, 68)
      ..lineTo(120, 124)
      ..lineTo(8, 124)
      ..close();
    canvas.drawPath(ridge, Paint()..color = const Color(0xFF1B1B1B));
    canvas.drawOval(
      const Rect.fromLTWH(32, 62, 28, 16),
      Paint()..color = const Color(0xFF4A4A30),
    );
    final ring = Path()
      ..moveTo(22, 92)
      ..quadraticBezierTo(64, 54, 106, 92);
    canvas.drawPath(
      ring,
      Paint()
        ..color = const Color(0xFFD4D3CF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5,
    );
    canvas.drawLine(
      const Offset(64, 24),
      const Offset(64, 112),
      Paint()
        ..color = const Color(0xFFB8BEC2)
        ..strokeWidth = 2.6,
    );
    canvas.drawCircle(
      const Offset(64, 69),
      5.5,
      Paint()..color = const Color(0xFF1B1B1B),
    );
    canvas.drawCircle(
      const Offset(64, 69),
      3.8,
      Paint()..color = const Color(0xFFF1C920),
    );
    canvas.restore();
    canvas.drawPath(
      diamond,
      Paint()
        ..color = const Color(0xFFD4D3CF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }

  void _paintAzureKeys(Canvas canvas) {
    final rr = RRect.fromRectAndRadius(
      const Rect.fromLTWH(10, 10, 108, 108),
      const Radius.circular(34),
    );
    canvas.save();
    canvas.clipRRect(rr);
    canvas.drawRect(
      const Rect.fromLTWH(10, 10, 108, 108),
      Paint()..color = const Color(0xFF2BAFB4),
    );
    canvas.drawCircle(
      const Offset(38, 40),
      32,
      Paint()..color = const Color(0xFF4CC1C8),
    );
    canvas.drawOval(
      const Rect.fromLTWH(16, 22, 46, 40),
      Paint()..color = const Color(0xFFA4D484),
    );
    canvas.drawOval(
      const Rect.fromLTWH(21, 26, 36, 32),
      Paint()..color = const Color(0xFF69BA78),
    );
    canvas.drawRect(
      const Rect.fromLTWH(74, 10, 36, 108),
      Paint()..color = const Color(0xFF69BA78),
    );
    canvas.drawRect(
      const Rect.fromLTWH(79, 10, 26, 108),
      Paint()..color = const Color(0xFFC0C9D0),
    );
    final buildingStroke = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    const rects = <Rect>[
      Rect.fromLTWH(83, 22, 12, 14),
      Rect.fromLTWH(83, 49, 12, 16),
      Rect.fromLTWH(83, 79, 12, 14),
    ];
    const fills = <Color>[
      Color(0xFFACC4DE),
      Color(0xFF8AA4CA),
      Color(0xFF7E9ABF),
    ];
    for (var i = 0; i < rects.length; i++) {
      canvas.drawRect(rects[i], Paint()..color = fills[i]);
      canvas.drawRect(rects[i], buildingStroke);
    }
    final overseas = Path()
      ..moveTo(18, 98)
      ..quadraticBezierTo(64, 110, 88, 62)
      ..quadraticBezierTo(94, 38, 92, 10);
    canvas.drawPath(
      overseas,
      Paint()
        ..color = const Color(0xFFFFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8.5,
    );
    canvas.drawPath(
      overseas,
      Paint()
        ..color = const Color(0xFFE3E9BE)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5,
    );
    canvas.drawCircle(
      const Offset(88, 62),
      5.8,
      Paint()..color = const Color(0xFFFFFFFF),
    );
    canvas.drawCircle(
      const Offset(88, 62),
      3.8,
      Paint()..color = const Color(0xFFE13F9C),
    );
    canvas.restore();
    canvas.drawRRect(
      rr,
      Paint()
        ..color = const Color(0xFFF2F4F4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );
  }

  void _paintClassicBadge(Canvas canvas) {
    final rr = RRect.fromRectAndRadius(
      const Rect.fromLTWH(12, 12, 104, 104),
      const Radius.circular(24),
    );
    canvas.save();
    canvas.clipRRect(rr);
    canvas.drawRect(
      const Rect.fromLTWH(12, 12, 104, 104),
      Paint()..color = const Color(0xFFF3F2ED),
    );
    canvas.drawRect(
      const Rect.fromLTWH(80, 12, 36, 104),
      Paint()..color = const Color(0xFF9BC6F7),
    );
    canvas.drawRect(
      const Rect.fromLTWH(22, 22, 32, 26),
      Paint()..color = const Color(0xFFC6E3B8),
    );
    canvas.drawLine(
      const Offset(12, 68),
      const Offset(116, 56),
      Paint()
        ..color = const Color(0xFF2563EB)
        ..strokeWidth = 6,
    );
    canvas.drawLine(
      const Offset(52, 12),
      const Offset(52, 116),
      Paint()
        ..color = const Color(0xFF6B7280)
        ..strokeWidth = 4,
    );
    canvas.restore();
    canvas.drawRRect(
      rr,
      Paint()
        ..color = const Color(0xFF2563EB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }

  void _paintFrontierLedger(Canvas canvas) {
    final circlePath = Path()..addOval(const Rect.fromLTWH(10, 10, 108, 108));
    canvas.save();
    canvas.clipPath(circlePath);
    canvas.drawRect(
      const Rect.fromLTWH(10, 10, 108, 108),
      Paint()..color = const Color(0xFFDFCFAF),
    );
    canvas.drawOval(
      const Rect.fromLTWH(12, 74, 44, 44),
      Paint()..color = const Color(0xFFD4B07A),
    );
    canvas.drawOval(
      const Rect.fromLTWH(76, 76, 44, 42),
      Paint()..color = const Color(0xFFAEB482),
    );
    final river = Path()
      ..moveTo(12, 42)
      ..quadraticBezierTo(48, 60, 68, 62)
      ..quadraticBezierTo(88, 62, 114, 24);
    canvas.drawPath(
      river,
      Paint()
        ..color = const Color(0xFF688699)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 11
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawOval(
      const Rect.fromLTWH(48, 52, 32, 22),
      Paint()..color = const Color(0xFF688699),
    );
    canvas.drawLine(
      const Offset(20, 20),
      const Offset(106, 98),
      Paint()
        ..color = const Color(0xFF1F1915)
        ..strokeWidth = 4,
    );
    canvas.drawLine(
      const Offset(12, 86),
      const Offset(116, 70),
      Paint()
        ..color = const Color(0xFF3B2D22)
        ..strokeWidth = 3,
    );
    canvas.drawCircle(
      const Offset(64, 64),
      6,
      Paint()..color = const Color(0xFFEFE4CE),
    );
    canvas.drawCircle(
      const Offset(64, 64),
      4,
      Paint()..color = const Color(0xFFB91C1C),
    );
    canvas.restore();
    canvas.drawPath(
      circlePath,
      Paint()
        ..color = const Color(0xFF4B3322)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
  }

  void _paintPhosphorWastes(Canvas canvas) {
    final rr = RRect.fromRectAndRadius(
      const Rect.fromLTWH(10, 10, 108, 108),
      const Radius.circular(20),
    );
    canvas.save();
    canvas.clipRRect(rr);
    canvas.drawRect(
      const Rect.fromLTWH(10, 10, 108, 108),
      Paint()..color = const Color(0xFF061209),
    );
    final gridPaint = Paint()
      ..color = const Color(0xFF124A26)
      ..strokeWidth = 1.2;
    for (final v in <double>[37, 64, 91]) {
      canvas.drawLine(Offset(v, 10), Offset(v, 118), gridPaint);
      canvas.drawLine(Offset(10, v), Offset(118, v), gridPaint);
    }
    final river = Path()
      ..moveTo(10, 104)
      ..quadraticBezierTo(60, 62, 118, 16);
    canvas.drawPath(
      river,
      Paint()
        ..color = const Color(0xFF1BFF80)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16,
    );
    canvas.drawPath(
      river,
      Paint()
        ..color = const Color(0xFF030804)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 11.5,
    );
    canvas.drawCircle(
      const Offset(88, 86),
      18,
      Paint()
        ..color = const Color(0xFF18D96B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawCircle(
      const Offset(60, 63),
      4,
      Paint()..color = const Color(0xFF1BFF80),
    );
    canvas.restore();
    canvas.drawRRect(
      rr,
      Paint()
        ..color = const Color(0xFF1BFF80)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.6,
    );
  }

  void _paintMidnightDrift(Canvas canvas) {
    final oct = Path()
      ..moveTo(36, 10)
      ..lineTo(92, 10)
      ..lineTo(118, 36)
      ..lineTo(118, 92)
      ..lineTo(92, 118)
      ..lineTo(36, 118)
      ..lineTo(10, 92)
      ..lineTo(10, 36)
      ..close();
    canvas.save();
    canvas.clipPath(oct);
    canvas.drawRect(
      const Rect.fromLTWH(10, 10, 108, 108),
      Paint()..color = const Color(0xFF060E22),
    );
    canvas.drawRect(
      const Rect.fromLTWH(44, 38, 44, 52),
      Paint()..color = const Color(0xFF10234E),
    );
    final yellowPaint = Paint()
      ..color = const Color(0xFFFACC15)
      ..strokeWidth = 2.4;
    canvas.drawLine(const Offset(54, 40), const Offset(54, 88), yellowPaint);
    canvas.drawLine(const Offset(70, 40), const Offset(70, 88), yellowPaint);
    canvas.drawLine(const Offset(46, 56), const Offset(86, 56), yellowPaint);
    canvas.drawLine(const Offset(46, 72), const Offset(86, 72), yellowPaint);
    canvas.drawOval(
      const Rect.fromLTWH(20, 22, 88, 84),
      Paint()
        ..color = const Color(0xFF22E58A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.2,
    );
    canvas.drawCircle(
      const Offset(68, 63),
      4.5,
      Paint()..color = const Color(0xFF38BDF8),
    );
    canvas.restore();
    canvas.drawPath(
      oct,
      Paint()
        ..color = const Color(0xFF22E58A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );
  }

  void _paintAmberPursuit(Canvas canvas) {
    final rr = RRect.fromRectAndRadius(
      const Rect.fromLTWH(10, 10, 108, 108),
      const Radius.circular(22),
    );
    canvas.save();
    canvas.clipRRect(rr);
    canvas.drawRect(
      const Rect.fromLTWH(10, 10, 108, 108),
      Paint()..color = const Color(0xFF181F26),
    );
    canvas.drawRect(
      const Rect.fromLTWH(10, 54, 52, 64),
      Paint()..color = const Color(0xFF32383F),
    );
    canvas.drawRect(
      const Rect.fromLTWH(74, 44, 44, 74),
      Paint()..color = const Color(0xFF32383F),
    );
    canvas.drawLine(
      const Offset(10, 84),
      const Offset(62, 84),
      Paint()
        ..color = const Color(0xFFCBD5E1)
        ..strokeWidth = 2.4,
    );
    canvas.drawOval(
      const Rect.fromLTWH(24, 24, 76, 78),
      Paint()
        ..color = const Color(0xFF22D3EE)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    final amberPath = Path()
      ..moveTo(36, 108)
      ..lineTo(36, 84)
      ..lineTo(58, 64)
      ..lineTo(88, 46);
    canvas.drawPath(
      amberPath,
      Paint()
        ..color = const Color(0xFFF59E0B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
    canvas.drawRRect(
      rr,
      Paint()
        ..color = const Color(0xFFF59E0B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.6,
    );
  }

  @override
  bool shouldRepaint(covariant _MapSkinEmblemPainter oldDelegate) {
    return oldDelegate.layout != layout;
  }
}
