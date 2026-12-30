import 'package:flutter/material.dart';

import '../../domain/map_skin.dart';

/// Preview cartográfico vetorial 100% offline/fictício desenhado em Canvas.
/// Compartilha a mesma [SkinPaletteSpec], hierarquia visual e regras de contraste
/// consumidas por `SkinProfile` e `MapFeatureMapper` no mapa real, servindo apenas
/// como referência de identidade visual (sem prometer igualdade geométrica).
/// Não utiliza mapas reais, tiles externos nem chamadas de API.
class MapSkinPreview extends StatelessWidget {
  const MapSkinPreview({
    required this.palette,
    required this.brightness,
    this.layout = MapPreviewLayout.classic,
    this.height = 152,
    super.key,
  });

  final SkinPaletteSpec palette;
  final Brightness brightness;
  final MapPreviewLayout layout;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: CustomPaint(
                painter: _FictitiousMapPainter(
                  palette: palette,
                  layout: layout,
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: palette.cardSurface.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: palette.cardBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      brightness == Brightness.dark
                          ? Icons.dark_mode_outlined
                          : Icons.light_mode_outlined,
                      size: 13,
                      color: palette.textPrimary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      brightness == Brightness.dark ? 'Noite' : 'Dia',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: palette.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FictitiousMapPainter extends CustomPainter {
  const _FictitiousMapPainter({
    required this.palette,
    required this.layout,
  });

  final SkinPaletteSpec palette;
  final MapPreviewLayout layout;

  @override
  void paint(Canvas canvas, Size size) {
    switch (layout) {
      case MapPreviewLayout.classic:
        _paintClassic(canvas, size);
      case MapPreviewLayout.sunsetCauseway:
        _paintNeonRiviera(canvas, size);
      case MapPreviewLayout.slateHarbor:
        _paintIronBorough(canvas, size);
      case MapPreviewLayout.obsidianGrid:
        _paintPacificHorizon(canvas, size);
      case MapPreviewLayout.azureKeys:
        _paintTropicPulse(canvas, size);
      case MapPreviewLayout.frontierLedger:
        _paintFrontierLedger(canvas, size);
      case MapPreviewLayout.phosphorWastes:
        _paintPhosphorWastes(canvas, size);
      case MapPreviewLayout.midnightDrift:
        _paintMidnightDrift(canvas, size);
      case MapPreviewLayout.amberPursuit:
        _paintAmberPursuit(canvas, size);
    }
  }

  void _fillBackground(Canvas canvas, double w, double h) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = palette.background,
    );
  }

  void _drawGrid(Canvas canvas, double w, double h, int cols, int rows) {
    final gridPaint = Paint()
      ..color = palette.gridAccent.withValues(alpha: 0.45)
      ..strokeWidth = 0.8;
    for (var i = 1; i < cols; i++) {
      final dx = w * (i / cols);
      canvas.drawLine(Offset(dx, 0), Offset(dx, h), gridPaint);
    }
    for (var j = 1; j < rows; j++) {
      final dy = h * (j / rows);
      canvas.drawLine(Offset(0, dy), Offset(w, dy), gridPaint);
    }
  }

  void _drawAvenue(Canvas canvas, Path path, {double width = 5.4}) {
    canvas.drawPath(
      path,
      Paint()
        ..color = palette.avenueCasing
        ..strokeWidth = width + 3.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = palette.primaryAvenue
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
  }

  void _drawStreet(Canvas canvas, Offset start, Offset end, {double width = 3.0}) {
    canvas.drawLine(
      start,
      end,
      Paint()
        ..color = palette.secondaryStreet
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawRouteAndMarker(
    Canvas canvas, {
    required Path routePath,
    required Offset markerPos,
    required Offset destPos,
  }) {
    canvas.drawPath(
      routePath,
      Paint()
        ..color = palette.routeCasing
        ..strokeWidth = 8.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
    canvas.drawPath(
      routePath,
      Paint()
        ..color = palette.routeStroke
        ..strokeWidth = 4.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );

    // Destino ilustrativo
    canvas.drawCircle(
      destPos,
      6.4,
      Paint()..color = palette.locationMarkerHalo,
    );
    canvas.drawCircle(
      destPos,
      3.9,
      Paint()..color = palette.routeStroke,
    );

    // Marcador de posição do usuário (halo + seta direcional nítida)
    canvas.drawCircle(
      markerPos,
      11.2,
      Paint()..color = palette.locationMarkerHalo,
    );
    canvas.drawCircle(
      markerPos,
      8.2,
      Paint()..color = palette.locationMarkerFill,
    );

    final arrowPath = Path()
      ..moveTo(markerPos.dx, markerPos.dy - 5.0)
      ..lineTo(markerPos.dx + 4.1, markerPos.dy + 3.7)
      ..lineTo(markerPos.dx, markerPos.dy + 1.8)
      ..lineTo(markerPos.dx - 4.1, markerPos.dy + 3.7)
      ..close();
    canvas.drawPath(arrowPath, Paint()..color = palette.locationMarkerHalo);
  }

  void _drawBlocks(Canvas canvas, List<Rect> rects, {double radius = 3.0}) {
    final paint = Paint()..color = palette.cityBlock;
    for (final rect in rects) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(radius)),
        paint,
      );
    }
  }

  void _drawBridgeDeck(
    Canvas canvas,
    Offset start,
    Offset end, {
    double width = 7.0,
  }) {
    final deckColor = palette.structureAccent ?? palette.avenueCasing;
    canvas.drawLine(
      start,
      end,
      Paint()
        ..color = deckColor
        ..strokeWidth = width + 3.5
        ..strokeCap = StrokeCap.butt,
    );
    canvas.drawLine(
      start,
      end,
      Paint()
        ..color = palette.primaryAvenue
        ..strokeWidth = width * 0.72
        ..strokeCap = StrokeCap.butt,
    );
  }

  /// Layout clássico preservado para as 4 skins base (Standard, Urban Neon, Retro Synthwave, Cyber City).
  void _paintClassic(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    _fillBackground(canvas, w, h);
    _drawGrid(canvas, w, h, 6, 4);

    final waterPath = Path()
      ..moveTo(w * 0.72, 0)
      ..quadraticBezierTo(w * 0.65, h * 0.45, w * 0.82, h)
      ..lineTo(w, h)
      ..lineTo(w, 0)
      ..close();
    canvas.drawPath(waterPath, Paint()..color = palette.water);

    final parkPaint = Paint()..color = palette.park;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.06, h * 0.12, w * 0.22, h * 0.26),
        const Radius.circular(6),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.46, h * 0.60, w * 0.18, h * 0.28),
        const Radius.circular(8),
      ),
      parkPaint,
    );

    _drawBlocks(
      canvas,
      <Rect>[
        Rect.fromLTWH(w * 0.08, h * 0.48, w * 0.16, h * 0.22),
        Rect.fromLTWH(w * 0.32, h * 0.14, w * 0.18, h * 0.18),
        Rect.fromLTWH(w * 0.33, h * 0.44, w * 0.14, h * 0.14),
        Rect.fromLTWH(w * 0.54, h * 0.16, w * 0.13, h * 0.22),
      ],
      radius: 4,
    );

    _drawStreet(canvas, Offset(0, h * 0.40), Offset(w * 0.72, h * 0.40));
    _drawStreet(canvas, Offset(w * 0.28, 0), Offset(w * 0.28, h));
    _drawStreet(canvas, Offset(w * 0.51, 0), Offset(w * 0.51, h * 0.88));

    final avenuePath = Path()
      ..moveTo(0, h * 0.76)
      ..quadraticBezierTo(w * 0.42, h * 0.70, w, h * 0.26);
    _drawAvenue(canvas, avenuePath);

    final routePath = Path()
      ..moveTo(w * 0.28, h * 0.84)
      ..lineTo(w * 0.28, h * 0.40)
      ..lineTo(w * 0.51, h * 0.40)
      ..lineTo(w * 0.64, h * 0.18);
    _drawRouteAndMarker(
      canvas,
      routePath: routePath,
      markerPos: Offset(w * 0.28, h * 0.64),
      destPos: Offset(w * 0.64, h * 0.18),
    );
  }

  /// 1. Concrete Harbor: bacia portuária com píeres angulares ao sul/oeste e malha urbana industrial densa.
  void _paintConcreteHarbor(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    _fillBackground(canvas, w, h);

    // Pátio industrial / zona de carga
    final industrialPaint = Paint()
      ..color = palette.terrainAccent ?? palette.cityBlock;
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.52, w * 0.62, h * 0.28),
      industrialPaint,
    );

    _drawGrid(canvas, w, h, 8, 5);

    // Porto / canal angular com docas retas
    final waterPath = Path()
      ..moveTo(0, h * 0.74)
      ..lineTo(w * 0.22, h * 0.74)
      ..lineTo(w * 0.22, h * 0.86)
      ..lineTo(w * 0.34, h * 0.86)
      ..lineTo(w * 0.34, h * 0.72)
      ..lineTo(w * 0.54, h * 0.72)
      ..lineTo(w * 0.66, h * 0.58)
      ..lineTo(w * 0.66, 0)
      ..lineTo(w * 0.79, 0)
      ..lineTo(w * 0.79, h * 0.72)
      ..lineTo(w, h * 0.78)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(waterPath, Paint()..color = palette.water);

    // Pequenos píeres de concreto
    final pierPaint = Paint()
      ..color = palette.structureAccent ?? palette.cityBlock;
    canvas.drawRect(Rect.fromLTWH(w * 0.08, h * 0.72, w * 0.04, h * 0.17), pierPaint);
    canvas.drawRect(Rect.fromLTWH(w * 0.41, h * 0.70, w * 0.045, h * 0.18), pierPaint);
    canvas.drawRect(Rect.fromLTWH(w * 0.86, h * 0.68, w * 0.04, h * 0.18), pierPaint);

    // Praça cívica/parque compacto
    canvas.drawRect(
      Rect.fromLTWH(w * 0.36, h * 0.10, w * 0.14, h * 0.16),
      Paint()..color = palette.park,
    );

    // Blocos urbanos densos e galpões portuários
    _drawBlocks(
      canvas,
      <Rect>[
        Rect.fromLTWH(w * 0.05, h * 0.08, w * 0.11, h * 0.18),
        Rect.fromLTWH(w * 0.19, h * 0.08, w * 0.13, h * 0.18),
        Rect.fromLTWH(w * 0.05, h * 0.32, w * 0.11, h * 0.16),
        Rect.fromLTWH(w * 0.19, h * 0.32, w * 0.13, h * 0.16),
        Rect.fromLTWH(w * 0.36, h * 0.32, w * 0.12, h * 0.16),
        Rect.fromLTWH(w * 0.51, h * 0.10, w * 0.11, h * 0.19),
        Rect.fromLTWH(w * 0.51, h * 0.34, w * 0.11, h * 0.16),
        Rect.fromLTWH(w * 0.07, h * 0.56, w * 0.20, h * 0.11),
        Rect.fromLTWH(w * 0.32, h * 0.56, w * 0.21, h * 0.11),
        Rect.fromLTWH(w * 0.83, h * 0.12, w * 0.12, h * 0.22),
        Rect.fromLTWH(w * 0.83, h * 0.42, w * 0.12, h * 0.20),
      ],
      radius: 2,
    );

    // Ruas secundárias ortogonais
    _drawStreet(canvas, Offset(0, h * 0.29), Offset(w * 0.66, h * 0.29));
    _drawStreet(canvas, Offset(0, h * 0.52), Offset(w * 0.66, h * 0.52));
    _drawStreet(canvas, Offset(w * 0.17, 0), Offset(w * 0.17, h * 0.72));
    _drawStreet(canvas, Offset(w * 0.34, 0), Offset(w * 0.34, h * 0.72));
    _drawStreet(canvas, Offset(w * 0.49, 0), Offset(w * 0.49, h * 0.72));
    _drawStreet(canvas, Offset(w * 0.80, h * 0.38), Offset(w, h * 0.38));

    // Via expressa elevada cruzando o canal
    final expressway = Path()
      ..moveTo(0, h * 0.66)
      ..lineTo(w * 0.44, h * 0.52)
      ..lineTo(w * 0.66, h * 0.22)
      ..lineTo(w, h * 0.22);
    _drawAvenue(canvas, expressway, width: 5.2);
    _drawBridgeDeck(
      canvas,
      Offset(w * 0.65, h * 0.22),
      Offset(w * 0.80, h * 0.22),
      width: 5.6,
    );

    final routePath = Path()
      ..moveTo(w * 0.17, h * 0.66)
      ..lineTo(w * 0.17, h * 0.29)
      ..lineTo(w * 0.49, h * 0.29)
      ..lineTo(w * 0.62, h * 0.22)
      ..lineTo(w * 0.86, h * 0.22);
    _drawRouteAndMarker(
      canvas,
      routePath: routePath,
      markerPos: Offset(w * 0.17, h * 0.56),
      destPos: Offset(w * 0.86, h * 0.22),
    );
  }

  /// 2. Neon Riviera: baía tropical litorânea a leste, ilha-barreira pastel e avenidas curvas dos anos 80.
  void _paintNeonRiviera(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    _fillBackground(canvas, w, h);

    // Oceano e baía tropical no setor leste
    final oceanPath = Path()
      ..moveTo(w * 0.48, 0)
      ..quadraticBezierTo(w * 0.42, h * 0.38, w * 0.55, h * 0.68)
      ..quadraticBezierTo(w * 0.62, h * 0.88, w * 0.56, h)
      ..lineTo(w, h)
      ..lineTo(w, 0)
      ..close();
    canvas.drawPath(oceanPath, Paint()..color = palette.water);

    // Faixa de areia pastel na costa
    final coastSand = Path()
      ..moveTo(w * 0.45, 0)
      ..quadraticBezierTo(w * 0.39, h * 0.38, w * 0.52, h * 0.69)
      ..quadraticBezierTo(w * 0.59, h * 0.88, w * 0.53, h)
      ..lineTo(w * 0.57, h)
      ..quadraticBezierTo(w * 0.63, h * 0.88, w * 0.56, h * 0.68)
      ..quadraticBezierTo(w * 0.43, h * 0.38, w * 0.49, 0)
      ..close();
    canvas.drawPath(
      coastSand,
      Paint()..color = palette.sandOrBeach ?? palette.accent,
    );

    // Ilha-barreira estilizada ao longo do litoral
    final barrierIsland = Path()
      ..moveTo(w * 0.72, h * 0.06)
      ..quadraticBezierTo(w * 0.63, h * 0.44, w * 0.76, h * 0.90)
      ..lineTo(w * 0.88, h * 0.86)
      ..quadraticBezierTo(w * 0.77, h * 0.44, w * 0.86, h * 0.08)
      ..close();
    canvas.drawPath(
      barrierIsland,
      Paint()..color = palette.sandOrBeach ?? palette.cityBlock,
    );
    final barrierUrban = Path()
      ..moveTo(w * 0.74, h * 0.12)
      ..quadraticBezierTo(w * 0.66, h * 0.44, w * 0.77, h * 0.84)
      ..lineTo(w * 0.84, h * 0.81)
      ..quadraticBezierTo(w * 0.74, h * 0.44, w * 0.82, h * 0.13)
      ..close();
    canvas.drawPath(barrierUrban, Paint()..color = palette.cityBlock);
    canvas.drawPath(
      barrierUrban,
      Paint()
        ..color = palette.structureAccent ?? palette.cityBlock
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    _drawGrid(canvas, w * 0.46, h, 4, 5);

    // Parques/mata intercalando #6B8641 e tom complementar mais escuro (#5B7336)
    final parkPaint = Paint()..color = palette.park;
    final parkAltPaint = Paint()..color = palette.terrainAccent ?? palette.park;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.06, h * 0.08, w * 0.15, h * 0.18),
        const Radius.circular(10),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.10, h * 0.12, w * 0.09, h * 0.10),
        const Radius.circular(6),
      ),
      parkAltPaint,
    );
    canvas.drawOval(
      Rect.fromLTWH(w * 0.25, h * 0.64, w * 0.16, h * 0.20),
      parkPaint,
    );
    canvas.drawOval(
      Rect.fromLTWH(w * 0.29, h * 0.69, w * 0.09, h * 0.11),
      parkAltPaint,
    );

    final sunsetBlocks = <Rect>[
      Rect.fromLTWH(w * 0.25, h * 0.09, w * 0.14, h * 0.16),
      Rect.fromLTWH(w * 0.07, h * 0.34, w * 0.14, h * 0.20),
      Rect.fromLTWH(w * 0.25, h * 0.34, w * 0.13, h * 0.22),
      Rect.fromLTWH(w * 0.07, h * 0.64, w * 0.14, h * 0.22),
    ];
    _drawBlocks(canvas, sunsetBlocks, radius: 5);
    final outlinePaint = Paint()
      ..color = palette.structureAccent ?? const Color(0xFF9B9C9B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    for (final rect in sunsetBlocks) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(5)),
        outlinePaint,
      );
    }

    // Ruas diagonais e transversais da área continental
    _drawStreet(canvas, Offset(0, h * 0.30), Offset(w * 0.43, h * 0.24));
    _drawStreet(canvas, Offset(0, h * 0.59), Offset(w * 0.48, h * 0.54));
    _drawStreet(canvas, Offset(w * 0.23, 0), Offset(w * 0.23, h));

    // Pontes-avenidas conectando o continente à ilha-barreira
    _drawBridgeDeck(
      canvas,
      Offset(w * 0.43, h * 0.24),
      Offset(w * 0.72, h * 0.24),
      width: 5.5,
    );
    _drawBridgeDeck(
      canvas,
      Offset(w * 0.50, h * 0.62),
      Offset(w * 0.75, h * 0.62),
      width: 5.5,
    );

    // Avenida litorânea neon curva
    final coastalAve = Path()
      ..moveTo(w * 0.41, 0)
      ..quadraticBezierTo(w * 0.35, h * 0.38, w * 0.49, h);
    _drawAvenue(canvas, coastalAve, width: 5.0);

    final islandAve = Path()
      ..moveTo(w * 0.79, h * 0.08)
      ..quadraticBezierTo(w * 0.71, h * 0.44, w * 0.81, h * 0.88);
    _drawAvenue(canvas, islandAve, width: 4.0);

    final routePath = Path()
      ..moveTo(w * 0.23, h * 0.86)
      ..lineTo(w * 0.23, h * 0.59)
      ..lineTo(w * 0.49, h * 0.62)
      ..lineTo(w * 0.74, h * 0.62)
      ..lineTo(w * 0.76, h * 0.26);
    _drawRouteAndMarker(
      canvas,
      routePath: routePath,
      markerPos: Offset(w * 0.46, h * 0.61),
      destPos: Offset(w * 0.76, h * 0.26),
    );
  }

  /// 4. Iron Borough: grande rio frio cortando dois distritos densos + ilha central industrial + três pontes metálicas.
  void _paintIronBorough(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    _fillBackground(canvas, w, h);

    // Zona industrial norte em tom chumbo
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w * 0.34, h * 0.26),
      Paint()..color = palette.terrainAccent ?? palette.cityBlock,
    );

    _drawGrid(canvas, w, h, 9, 5);

    // Rio largo dividindo os bairros oeste e leste
    final riverPath = Path()
      ..moveTo(w * 0.34, 0)
      ..quadraticBezierTo(w * 0.41, h * 0.50, w * 0.31, h)
      ..lineTo(w * 0.62, h)
      ..quadraticBezierTo(w * 0.68, h * 0.50, w * 0.58, 0)
      ..close();
    canvas.drawPath(riverPath, Paint()..color = palette.water);

    // Ilha central portuária/ferroviária no meio do rio
    final islandPath = Path()
      ..moveTo(w * 0.44, h * 0.14)
      ..lineTo(w * 0.55, h * 0.18)
      ..lineTo(w * 0.57, h * 0.78)
      ..lineTo(w * 0.43, h * 0.82)
      ..lineTo(w * 0.41, h * 0.44)
      ..close();
    canvas.drawPath(islandPath, Paint()..color = palette.background);

    // Parque retangular frio na ilha
    canvas.drawRect(
      Rect.fromLTWH(w * 0.45, h * 0.34, w * 0.08, h * 0.20),
      Paint()..color = palette.park,
    );

    // Blocos densos em ambos os distritos e na ilha
    _drawBlocks(
      canvas,
      <Rect>[
        // Bairro oeste
        Rect.fromLTWH(w * 0.04, h * 0.06, w * 0.12, h * 0.14),
        Rect.fromLTWH(w * 0.19, h * 0.06, w * 0.11, h * 0.14),
        Rect.fromLTWH(w * 0.04, h * 0.30, w * 0.12, h * 0.16),
        Rect.fromLTWH(w * 0.19, h * 0.30, w * 0.11, h * 0.16),
        Rect.fromLTWH(w * 0.04, h * 0.54, w * 0.12, h * 0.16),
        Rect.fromLTWH(w * 0.19, h * 0.54, w * 0.11, h * 0.16),
        Rect.fromLTWH(w * 0.04, h * 0.76, w * 0.24, h * 0.16),
        // Ilha central
        Rect.fromLTWH(w * 0.45, h * 0.20, w * 0.08, h * 0.10),
        Rect.fromLTWH(w * 0.45, h * 0.60, w * 0.08, h * 0.14),
        // Bairro leste
        Rect.fromLTWH(w * 0.68, h * 0.08, w * 0.12, h * 0.18),
        Rect.fromLTWH(w * 0.83, h * 0.08, w * 0.12, h * 0.18),
        Rect.fromLTWH(w * 0.68, h * 0.34, w * 0.12, h * 0.18),
        Rect.fromLTWH(w * 0.83, h * 0.34, w * 0.12, h * 0.18),
        Rect.fromLTWH(w * 0.68, h * 0.60, w * 0.27, h * 0.14),
        Rect.fromLTWH(w * 0.68, h * 0.78, w * 0.27, h * 0.14),
      ],
      radius: 1.8,
    );

    // Malha urbana rígida nos dois lados
    _drawStreet(canvas, Offset(w * 0.17, 0), Offset(w * 0.17, h), width: 2.6);
    _drawStreet(canvas, Offset(w * 0.81, 0), Offset(w * 0.81, h), width: 2.6);
    _drawStreet(canvas, Offset(0, h * 0.25), Offset(w * 0.34, h * 0.25), width: 2.6);
    _drawStreet(canvas, Offset(0, h * 0.50), Offset(w * 0.35, h * 0.50), width: 2.6);
    _drawStreet(canvas, Offset(w * 0.65, h * 0.56), Offset(w, h * 0.56), width: 2.6);

    // Três pontes metálicas transversais
    _drawBridgeDeck(canvas, Offset(w * 0.34, h * 0.25), Offset(w * 0.63, h * 0.25), width: 4.5);
    _drawBridgeDeck(canvas, Offset(w * 0.35, h * 0.50), Offset(w * 0.66, h * 0.50), width: 5.2);
    _drawBridgeDeck(canvas, Offset(w * 0.31, h * 0.74), Offset(w * 0.65, h * 0.74), width: 4.5);

    // Eixo arterial atravessando a ilha de norte a sul
    final spine = Path()
      ..moveTo(w * 0.49, h * 0.06)
      ..lineTo(w * 0.49, h * 0.90);
    _drawAvenue(canvas, spine, width: 4.0);

    final routePath = Path()
      ..moveTo(w * 0.17, h * 0.86)
      ..lineTo(w * 0.17, h * 0.50)
      ..lineTo(w * 0.49, h * 0.50)
      ..lineTo(w * 0.49, h * 0.25)
      ..lineTo(w * 0.81, h * 0.25);
    _drawRouteAndMarker(
      canvas,
      routePath: routePath,
      markerPos: Offset(w * 0.26, h * 0.50),
      destPos: Offset(w * 0.81, h * 0.25),
    );
  }

  /// 5. Pacific Horizon: oceano e praia dourada a oeste, colinas verdes a nordeste e faixas áridas a sudeste.
  void _paintPacificHorizon(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    _fillBackground(canvas, w, h);

    // Faixa árida / desértica ao sudeste
    final aridPath = Path()
      ..moveTo(w * 0.68, h * 0.62)
      ..quadraticBezierTo(w * 0.84, h * 0.52, w, h * 0.58)
      ..lineTo(w, h)
      ..lineTo(w * 0.58, h)
      ..close();
    canvas.drawPath(
      aridPath,
      Paint()..color = palette.terrainAccent ?? palette.sandOrBeach ?? palette.background,
    );

    // Colinas verdes onduladas ao nordeste
    final hillsPath = Path()
      ..moveTo(w * 0.34, 0)
      ..quadraticBezierTo(w * 0.46, h * 0.26, w * 0.66, h * 0.22)
      ..quadraticBezierTo(w * 0.86, h * 0.18, w, h * 0.42)
      ..lineTo(w, 0)
      ..close();
    canvas.drawPath(
      hillsPath,
      Paint()..color = palette.ridgeOrHill ?? palette.park,
    );

    // Linha de água costeira ensolarada no oeste
    final seaPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.22, 0)
      ..quadraticBezierTo(w * 0.14, h * 0.48, w * 0.30, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(seaPath, Paint()..color = palette.water);

    // Praia dourada larga acompanhando toda a curva da costa
    final beachPath = Path()
      ..moveTo(w * 0.20, 0)
      ..quadraticBezierTo(w * 0.12, h * 0.48, w * 0.28, h)
      ..lineTo(w * 0.35, h)
      ..quadraticBezierTo(w * 0.19, h * 0.48, w * 0.27, 0)
      ..close();
    canvas.drawPath(
      beachPath,
      Paint()..color = palette.sandOrBeach ?? palette.background,
    );

    _drawGrid(canvas, w, h, 7, 5);

    // Parque urbano ensolarado
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.44, h * 0.30, w * 0.16, h * 0.16),
        const Radius.circular(10),
      ),
      Paint()..color = palette.park,
    );

    // Quarteirões espaçosos de cidade litorânea
    _drawBlocks(
      canvas,
      <Rect>[
        Rect.fromLTWH(w * 0.30, h * 0.12, w * 0.11, h * 0.16),
        Rect.fromLTWH(w * 0.31, h * 0.34, w * 0.10, h * 0.20),
        Rect.fromLTWH(w * 0.34, h * 0.62, w * 0.14, h * 0.18),
        Rect.fromLTWH(w * 0.52, h * 0.56, w * 0.14, h * 0.16),
        Rect.fromLTWH(w * 0.64, h * 0.30, w * 0.15, h * 0.18),
        Rect.fromLTWH(w * 0.82, h * 0.34, w * 0.12, h * 0.16),
      ],
      radius: 4,
    );

    // Avenidas largas geométricas
    _drawStreet(canvas, Offset(w * 0.28, h * 0.56), Offset(w * 0.84, h * 0.56), width: 3.4);
    _drawStreet(canvas, Offset(w * 0.62, h * 0.18), Offset(w * 0.62, h * 0.96), width: 3.2);

    // Via litorânea panorâmica + avenida principal para as colinas
    final coastDrive = Path()
      ..moveTo(w * 0.29, 0)
      ..quadraticBezierTo(w * 0.21, h * 0.48, w * 0.37, h);
    _drawAvenue(canvas, coastDrive, width: 5.4);

    final hillBoulevard = Path()
      ..moveTo(w * 0.26, h * 0.36)
      ..quadraticBezierTo(w * 0.54, h * 0.42, w * 0.94, h * 0.16);
    _drawAvenue(canvas, hillBoulevard, width: 5.0);

    final routePath = Path()
      ..moveTo(w * 0.34, h * 0.86)
      ..quadraticBezierTo(w * 0.24, h * 0.54, w * 0.27, h * 0.36)
      ..quadraticBezierTo(w * 0.55, h * 0.42, w * 0.86, h * 0.21);
    _drawRouteAndMarker(
      canvas,
      routePath: routePath,
      markerPos: Offset(w * 0.28, h * 0.62),
      destPos: Offset(w * 0.86, h * 0.21),
    );
  }

  /// 6. Tropic Pulse: arquipélago contemporâneo com canais sinuosos, duas ilhas verdes, áreas alagadas e pontes modernas.
  void _paintTropicPulse(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    _fillBackground(canvas, w, h);

    // Áreas alagadas / manguezal no sudoeste
    final wetlandColor = palette.wetland ?? palette.park;
    final marshPath = Path()
      ..moveTo(0, h * 0.56)
      ..quadraticBezierTo(w * 0.18, h * 0.52, w * 0.28, h * 0.68)
      ..quadraticBezierTo(w * 0.34, h * 0.84, w * 0.22, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(marshPath, Paint()..color = wetlandColor);

    // Lagoas e canais recortando o litoral
    final waterPaint = Paint()..color = palette.water;
    final bayPath = Path()
      ..moveTo(w * 0.44, 0)
      ..quadraticBezierTo(w * 0.36, h * 0.32, w * 0.50, h * 0.52)
      ..quadraticBezierTo(w * 0.34, h * 0.72, w * 0.42, h)
      ..lineTo(w, h)
      ..lineTo(w, 0)
      ..close();
    canvas.drawPath(bayPath, waterPaint);

    // Canal secundário entrando na área urbana oeste
    final canalPath = Path()
      ..moveTo(0, h * 0.34)
      ..quadraticBezierTo(w * 0.20, h * 0.26, w * 0.42, h * 0.38);
    canvas.drawPath(
      canalPath,
      Paint()
        ..color = palette.water
        ..strokeWidth = 10.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );

    // Ilha tropical norte com orla de areia e vegetação
    final northIslandSand = Path()
      ..addOval(Rect.fromLTWH(w * 0.60, h * 0.08, w * 0.29, h * 0.30));
    canvas.drawPath(
      northIslandSand,
      Paint()..color = palette.sandOrBeach ?? palette.background,
    );
    canvas.drawOval(
      Rect.fromLTWH(w * 0.63, h * 0.11, w * 0.23, h * 0.24),
      Paint()..color = palette.park,
    );

    // Ilha contemporânea sul com quadras costeiras
    final southIsland = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.56, h * 0.50, w * 0.34, h * 0.36),
          const Radius.circular(24),
        ),
      );
    canvas.drawPath(southIsland, Paint()..color = palette.background);
    canvas.drawOval(
      Rect.fromLTWH(w * 0.61, h * 0.56, w * 0.12, h * 0.14),
      Paint()..color = palette.park,
    );

    // Pequenos focos de água nas áreas alagadas
    canvas.drawOval(
      Rect.fromLTWH(w * 0.06, h * 0.68, w * 0.09, h * 0.10),
      waterPaint,
    );
    canvas.drawOval(
      Rect.fromLTWH(w * 0.16, h * 0.80, w * 0.08, h * 0.08),
      waterPaint,
    );

    // Quarteirões em cinza do anexo com construções em tons de azul (claro, médio e escuro) e contornos brancos
    final azureBlocks = <Rect>[
      Rect.fromLTWH(w * 0.06, h * 0.09, w * 0.13, h * 0.16),
      Rect.fromLTWH(w * 0.24, h * 0.09, w * 0.13, h * 0.15),
      Rect.fromLTWH(w * 0.08, h * 0.42, w * 0.14, h * 0.12),
      Rect.fromLTWH(w * 0.26, h * 0.44, w * 0.12, h * 0.14),
      Rect.fromLTWH(w * 0.76, h * 0.56, w * 0.10, h * 0.11),
      Rect.fromLTWH(w * 0.74, h * 0.70, w * 0.11, h * 0.10),
      Rect.fromLTWH(w * 0.70, h * 0.17, w * 0.08, h * 0.10),
    ];
    final lightBlue = palette.terrainAccent ?? const Color(0xFFACC4DE);
    final darkBlue = palette.structureAccent ?? const Color(0xFF7E9ABF);
    final azureColors = <Color>[
      palette.cityBlock,
      lightBlue,
      palette.cityBlock,
      darkBlue,
      lightBlue,
      palette.cityBlock,
      darkBlue,
    ];
    final buildingStroke = Paint()
      ..color = palette.avenueCasing
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (var i = 0; i < azureBlocks.length; i++) {
      final blockRRect = RRect.fromRectAndRadius(
        azureBlocks[i],
        const Radius.circular(3.5),
      );
      canvas.drawRRect(blockRRect, Paint()..color = azureColors[i]);
      canvas.drawRRect(blockRRect, buildingStroke);
    }

    // Ruas e pontes modernas conectando ilhas ao continente
    _drawStreet(canvas, Offset(w * 0.21, 0), Offset(w * 0.21, h * 0.56), width: 3.0);
    _drawStreet(canvas, Offset(w * 0.64, h * 0.68), Offset(w * 0.88, h * 0.68), width: 2.8);

    _drawBridgeDeck(
      canvas,
      Offset(w * 0.40, h * 0.20),
      Offset(w * 0.65, h * 0.20),
      width: 4.8,
    );
    _drawBridgeDeck(
      canvas,
      Offset(w * 0.39, h * 0.66),
      Offset(w * 0.60, h * 0.66),
      width: 5.0,
    );
    _drawBridgeDeck(
      canvas,
      Offset(w * 0.74, h * 0.35),
      Offset(w * 0.74, h * 0.54),
      width: 4.4,
    );

    // Avenida principal em amarelo claro com calçadas brancas
    final mainAve = Path()
      ..moveTo(0, h * 0.18)
      ..lineTo(w * 0.40, h * 0.20)
      ..quadraticBezierTo(w * 0.35, h * 0.48, w * 0.40, h * 0.66);
    _drawAvenue(canvas, mainAve, width: 5.0);

    final routePath = Path()
      ..moveTo(w * 0.21, h * 0.50)
      ..lineTo(w * 0.21, h * 0.20)
      ..lineTo(w * 0.74, h * 0.20)
      ..lineTo(w * 0.74, h * 0.68)
      ..lineTo(w * 0.83, h * 0.68);
    _drawRouteAndMarker(
      canvas,
      routePath: routePath,
      markerPos: Offset(w * 0.46, h * 0.20),
      destPos: Offset(w * 0.83, h * 0.68),
    );
  }

  /// 7. Frontier Ledger: pergaminho com curvas de nível, mesa ocre, pântano oliva, rios e ferrovia.
  void _paintFrontierLedger(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    _fillBackground(canvas, w, h);

    final mesa = Path()
      ..moveTo(0, h * 0.56)
      ..quadraticBezierTo(w * 0.22, h * 0.52, w * 0.34, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      mesa,
      Paint()..color = palette.sandOrBeach ?? palette.terrainAccent ?? palette.background,
    );

    final bayou = Path()
      ..moveTo(w * 0.68, h * 0.62)
      ..quadraticBezierTo(w * 0.82, h * 0.54, w, h * 0.64)
      ..lineTo(w, h)
      ..lineTo(w * 0.62, h)
      ..close();
    canvas.drawPath(bayou, Paint()..color = palette.park);

    final contourPaint = Paint()
      ..color = palette.gridAccent.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    for (var i = 0; i < 3; i++) {
      final inset = i * 10.0;
      canvas.drawOval(
        Rect.fromLTWH(w * 0.08 + inset, h * 0.10 + inset * 0.6, w * 0.28 - inset, h * 0.24 - inset * 0.6),
        contourPaint,
      );
    }

    final river = Path()
      ..moveTo(w * 0.05, h * 0.36)
      ..quadraticBezierTo(w * 0.34, h * 0.44, w * 0.48, h * 0.50)
      ..quadraticBezierTo(w * 0.66, h * 0.56, w * 0.88, h * 0.12);
    canvas.drawPath(
      river,
      Paint()
        ..color = palette.water
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawOval(
      Rect.fromLTWH(w * 0.38, h * 0.38, w * 0.22, h * 0.24),
      Paint()..color = palette.water,
    );

    _drawBlocks(
      canvas,
      <Rect>[
        Rect.fromLTWH(w * 0.24, h * 0.22, w * 0.08, h * 0.09),
        Rect.fromLTWH(w * 0.66, h * 0.46, w * 0.09, h * 0.09),
      ],
      radius: 1.5,
    );

    final dirtRoad = Path()
      ..moveTo(0, h * 0.72)
      ..quadraticBezierTo(w * 0.38, h * 0.66, w * 0.92, h * 0.44);
    _drawAvenue(canvas, dirtRoad, width: 3.4);

    final railroad = Path()
      ..moveTo(w * 0.14, 0)
      ..quadraticBezierTo(w * 0.48, h * 0.34, w * 0.86, h);
    canvas.drawPath(
      railroad,
      Paint()
        ..color = palette.structureAccent ?? palette.primaryAvenue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2,
    );

    final routePath = Path()
      ..moveTo(w * 0.18, h * 0.70)
      ..quadraticBezierTo(w * 0.40, h * 0.66, w * 0.68, h * 0.52)
      ..lineTo(w * 0.82, h * 0.46);
    _drawRouteAndMarker(
      canvas,
      routePath: routePath,
      markerPos: Offset(w * 0.38, h * 0.66),
      destPos: Offset(w * 0.82, h * 0.46),
    );
  }

  /// 8. Phosphor Wastes: terminal CRT monocromático verde com grade tática e ruínas radiais.
  void _paintPhosphorWastes(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    _fillBackground(canvas, w, h);
    _drawGrid(canvas, w, h, 8, 5);

    final river = Path()
      ..moveTo(0, h * 0.88)
      ..quadraticBezierTo(w * 0.38, h * 0.54, w * 0.82, 0);
    canvas.drawPath(
      river,
      Paint()
        ..color = palette.primaryAvenue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20,
    );
    canvas.drawPath(
      river,
      Paint()
        ..color = palette.water
        ..style = PaintingStyle.stroke
        ..strokeWidth = 15,
    );

    final plazaCenter = Offset(w * 0.72, h * 0.64);
    final vectorPaint = Paint()
      ..color = palette.secondaryStreet
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawCircle(plazaCenter, h * 0.24, vectorPaint);
    canvas.drawCircle(plazaCenter, h * 0.10, vectorPaint);
    _drawStreet(canvas, Offset(w * 0.48, h * 0.64), Offset(w * 0.96, h * 0.64), width: 1.8);
    _drawStreet(canvas, Offset(w * 0.72, h * 0.30), Offset(w * 0.72, h * 0.98), width: 1.8);

    final bridge = Path()
      ..moveTo(w * 0.26, h * 0.44)
      ..lineTo(w * 0.72, h * 0.64);
    _drawAvenue(canvas, bridge, width: 3.4);

    final routePath = Path()
      ..moveTo(w * 0.26, h * 0.44)
      ..lineTo(w * 0.52, h * 0.55)
      ..lineTo(w * 0.72, h * 0.64);
    _drawRouteAndMarker(
      canvas,
      routePath: routePath,
      markerPos: Offset(w * 0.36, h * 0.48),
      destPos: Offset(w * 0.72, h * 0.64),
    );
  }

  /// 9. Midnight Drift: blueprint azul noturno com grade cobalto, ruas amarelas e anel esmeralda.
  void _paintMidnightDrift(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    _fillBackground(canvas, w, h);
    _drawGrid(canvas, w, h, 8, 6);

    final bay = Path()
      ..moveTo(w * 0.30, 0)
      ..lineTo(w * 0.80, 0)
      ..quadraticBezierTo(w * 0.70, h * 0.55, w * 0.84, h)
      ..lineTo(w * 0.28, h)
      ..quadraticBezierTo(w * 0.36, h * 0.50, w * 0.30, 0)
      ..close();
    canvas.drawPath(bay, Paint()..color = palette.water);

    final island = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.40, h * 0.22, w * 0.26, h * 0.56),
      const Radius.circular(14),
    );
    canvas.drawRRect(island, Paint()..color = palette.cityBlock);

    // Ruas amarelas na ilha e na encosta noroeste
    _drawStreet(canvas, Offset(w * 0.46, h * 0.24), Offset(w * 0.46, h * 0.76), width: 2.2);
    _drawStreet(canvas, Offset(w * 0.58, h * 0.24), Offset(w * 0.58, h * 0.76), width: 2.2);
    _drawStreet(canvas, Offset(w * 0.42, h * 0.42), Offset(w * 0.64, h * 0.42), width: 2.2);
    _drawStreet(canvas, Offset(w * 0.42, h * 0.60), Offset(w * 0.64, h * 0.60), width: 2.2);
    _drawStreet(canvas, Offset(w * 0.08, h * 0.22), Offset(w * 0.24, h * 0.30), width: 2.4);
    _drawStreet(canvas, Offset(w * 0.24, h * 0.30), Offset(w * 0.08, h * 0.40), width: 2.4);

    // Via expressa esmeralda em arco com pontes
    final express = Path()
      ..moveTo(w * 0.14, h * 0.88)
      ..quadraticBezierTo(w * 0.42, h * 0.08, w * 0.90, h * 0.38);
    _drawAvenue(canvas, express, width: 4.8);

    final routePath = Path()
      ..moveTo(w * 0.22, h * 0.72)
      ..lineTo(w * 0.46, h * 0.42)
      ..lineTo(w * 0.58, h * 0.42)
      ..lineTo(w * 0.86, h * 0.36);
    _drawRouteAndMarker(
      canvas,
      routePath: routePath,
      markerPos: Offset(w * 0.46, h * 0.42),
      destPos: Offset(w * 0.86, h * 0.36),
    );
  }

  /// 10. Amber Pursuit: asfalto grafite, canais escuros, anel ciano e rota tática âmbar.
  void _paintAmberPursuit(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    _fillBackground(canvas, w, h);

    // Rio dividindo os distritos
    final canal = Path()
      ..moveTo(0, h * 0.38)
      ..quadraticBezierTo(w * 0.50, h * 0.46, w * 0.62, 0)
      ..lineTo(w * 0.74, 0)
      ..quadraticBezierTo(w * 0.66, h * 0.56, w * 0.66, h)
      ..lineTo(w * 0.54, h)
      ..quadraticBezierTo(w * 0.52, h * 0.54, 0, h * 0.48)
      ..close();
    canvas.drawPath(canal, Paint()..color = palette.water);

    _drawBlocks(
      canvas,
      <Rect>[
        Rect.fromLTWH(w * 0.08, h * 0.56, w * 0.16, h * 0.16),
        Rect.fromLTWH(w * 0.28, h * 0.56, w * 0.18, h * 0.16),
        Rect.fromLTWH(w * 0.08, h * 0.76, w * 0.16, h * 0.16),
        Rect.fromLTWH(w * 0.72, h * 0.22, w * 0.20, h * 0.24),
      ],
      radius: 2.5,
    );

    _drawStreet(canvas, Offset(w * 0.26, h * 0.50), Offset(w * 0.26, h), width: 2.4);
    _drawStreet(canvas, Offset(0, h * 0.74), Offset(w * 0.54, h * 0.74), width: 2.4);
    _drawStreet(canvas, Offset(w * 0.66, h * 0.56), Offset(w, h * 0.56), width: 2.4);

    final loopFreeway = Path()
      ..addOval(Rect.fromLTWH(w * 0.16, h * 0.18, w * 0.68, h * 0.66));
    _drawAvenue(canvas, loopFreeway, width: 4.8);

    final routePath = Path()
      ..moveTo(w * 0.26, h * 0.90)
      ..lineTo(w * 0.26, h * 0.74)
      ..lineTo(w * 0.54, h * 0.54)
      ..lineTo(w * 0.80, h * 0.34);
    _drawRouteAndMarker(
      canvas,
      routePath: routePath,
      markerPos: Offset(w * 0.44, h * 0.61),
      destPos: Offset(w * 0.80, h * 0.34),
    );
  }

  @override
  bool shouldRepaint(covariant _FictitiousMapPainter oldDelegate) {
    return oldDelegate.palette != palette || oldDelegate.layout != layout;
  }
}
