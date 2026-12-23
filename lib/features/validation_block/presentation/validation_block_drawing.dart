import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:ndt_suite/features/flaw_acceptance/domain/flaw_acceptance_evaluator.dart';
import 'package:ndt_suite/features/validation_block/domain/validation_block_designer.dart';

class ValidationBlockDrawingPainter extends CustomPainter {
  const ValidationBlockDrawingPainter({
    required this.design,
    required this.input,
    required this.blockId,
    required this.drawingNumber,
    required this.materialSpecification,
    required this.preparedBy,
  });

  final ValidationBlockDesign design;
  final ValidationBlockInput input;
  final String blockId;
  final String drawingNumber;
  final String materialSpecification;
  final String preparedBy;

  static const _ink = Color(0xFF0F172A);
  static const _muted = Color(0xFF475569);
  static const _line = Color(0xFFCBD5E1);
  static const _blue = Color(0xFF2563EB);
  static const _red = Color(0xFFDC2626);
  static const _green = Color(0xFF059669);
  static const _steel = Color(0xFFE2E8F0);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 1240, size.height / 960);
    _drawSheet(canvas);
    canvas.restore();
  }

  void _drawSheet(Canvas canvas) {
    _drawRect(
      canvas,
      const Rect.fromLTWH(12, 12, 1216, 936),
      Colors.white,
      _ink,
      2.5,
    );
    _drawRect(
      canvas,
      const Rect.fromLTWH(20, 20, 1200, 920),
      Colors.white,
      _ink,
      1,
    );
    _drawRect(canvas, const Rect.fromLTWH(20, 20, 1200, 32), _ink);
    _drawText(
      canvas,
      'DRAFT — VALIDATION BLOCK SKETCH — ${blockId.toUpperCase()} '
      '(${_accessLabel()})',
      34,
      40,
      color: Colors.white,
      size: 12,
      weight: FontWeight.w800,
      maxWidth: 850,
    );
    _drawText(
      canvas,
      '${_grooveLabel()} GROOVE | UNITS: MM',
      1205,
      40,
      color: const Color(0xFF93C5FD),
      size: 10,
      weight: FontWeight.w700,
      align: TextAlign.right,
      maxWidth: 300,
    );
    _drawPlanView(canvas);
    _drawLongitudinalView(canvas);
    _drawGrooveSection(canvas);
    _drawScheduleAndNotes(canvas);
    _drawTitleBlock(canvas);
  }

  void _drawPlanView(Canvas canvas) {
    const x = 75.0;
    const y = 76.0;
    const width = 660.0;
    const height = 192.0;
    final middleY = y + height / 2;
    final plottedLength = math.max(
      input.lengthMm,
      design.minimumRequiredLengthMm,
    );
    final scaleLength = width / math.max(plottedLength, 100);
    double mapX(double mm) => x + mm * scaleLength;
    final grooveScale = math.min(
      3.2,
      (height * 0.45) / math.max(design.groove.odWidthMm, 15),
    );
    final topLeft = design.groove.leftOdHalfWidthMm * grooveScale;
    final topRight = design.groove.rightOdHalfWidthMm * grooveScale;
    final rootLeft = design.groove.leftRootHalfWidthMm * grooveScale;
    final rootRight = design.groove.rightRootHalfWidthMm * grooveScale;

    _drawText(
      canvas,
      'VIEW A — PLAN VIEW (TOP OD SURFACE & AXIAL DEFECT LAYOUT)',
      34,
      68,
      size: 11,
      weight: FontWeight.w800,
    );
    _drawRect(
      canvas,
      const Rect.fromLTWH(x, y, width, height),
      const Color(0xFFF8FAFC),
      _ink,
      2,
    );
    _drawRect(
      canvas,
      const Rect.fromLTWH(x + 1, y + 1, width - 2, 24),
      const Color(0xFFDBEAFE),
    );
    _drawText(
      canvas,
      '▼ SCAN ACCESS SIDE (NEAR SIDE)',
      x + 10,
      y + 16,
      color: const Color(0xFF1E40AF),
      size: 9.5,
      weight: FontWeight.w800,
    );
    _drawText(
      canvas,
      'FAR SIDE (OPPOSITE) ▲',
      x + width - 10,
      y + height - 8,
      color: _muted,
      size: 9.5,
      weight: FontWeight.w800,
      align: TextAlign.right,
    );

    _drawRect(
      canvas,
      Rect.fromLTRB(x, middleY - topLeft, x + width, middleY + topRight),
      _steel,
      _muted,
      1.2,
    );
    _drawLine(
      canvas,
      Offset(x, middleY - rootLeft),
      Offset(x + width, middleY - rootLeft),
      color: const Color(0xFF64748B),
      dash: true,
    );
    _drawLine(
      canvas,
      Offset(x, middleY + rootRight),
      Offset(x + width, middleY + rootRight),
      color: const Color(0xFF64748B),
      dash: true,
    );
    _drawLine(
      canvas,
      Offset(x - 10, middleY),
      Offset(x + width + 10, middleY),
      color: _ink,
      dash: true,
    );

    for (var index = 0; index < design.placedFlaws.length; index++) {
      final flaw = design.placedFlaws[index];
      final centerX = mapX(flaw.centerXMm);
      final lengthPx = math.max(12.0, flaw.lengthMm * scaleLength);
      final yPosition = switch (flaw.side) {
        ValidationBlockGrooveSide.near =>
          flaw.type == ValidationBlockFlawType.od
              ? middleY - topLeft
              : middleY - math.max(6, rootLeft + (topLeft - rootLeft) * 0.45),
        ValidationBlockGrooveSide.far =>
          flaw.type == ValidationBlockFlawType.od
              ? middleY + topRight
              : middleY +
                    math.max(6, rootRight + (topRight - rootRight) * 0.45),
        ValidationBlockGrooveSide.centerline => middleY,
      };
      final color = _flawColor(flaw.type);
      final labelY = index.isEven ? y + 18 : y + height - 10;
      final leaderY = index.isEven ? y + 22 : y + height - 22;
      _drawRect(
        canvas,
        Rect.fromCenter(
          center: Offset(centerX, yPosition),
          width: lengthPx,
          height: 6,
        ),
        color.withValues(
          alpha: flaw.type == ValidationBlockFlawType.od ? 0.9 : 0.35,
        ),
        color,
        1.2,
      );
      if (flaw.type != ValidationBlockFlawType.od) {
        _drawLine(
          canvas,
          Offset(centerX - lengthPx / 2, yPosition - 3),
          Offset(centerX + lengthPx / 2, yPosition - 3),
          color: color,
          dash: true,
        );
      }
      _drawLine(
        canvas,
        Offset(centerX, index.isEven ? yPosition - 4 : yPosition + 4),
        Offset(centerX, leaderY),
        color: color,
        width: 1,
      );
      _drawText(
        canvas,
        '${flaw.id} (${_flawTypeLabel(flaw.type)}-${_sideLabel(flaw.side)})',
        centerX,
        labelY,
        color: color,
        size: 9,
        weight: FontWeight.w800,
        align: TextAlign.center,
        maxWidth: 100,
      );
    }

    final dimensionY = y + height + 22;
    final first = design.placedFlaws.isEmpty ? null : design.placedFlaws.first;
    final last = design.placedFlaws.isEmpty ? null : design.placedFlaws.last;
    if (first != null && last != null) {
      _dimension(
        canvas,
        Offset(x, dimensionY),
        Offset(mapX(first.startXMm), dimensionY),
        'M_L=${input.leftMarginMm.toStringAsFixed(0)}',
      );
      for (var i = 0; i < design.placedFlaws.length - 1; i++) {
        final current = design.placedFlaws[i];
        final next = design.placedFlaws[i + 1];
        _dimension(
          canvas,
          Offset(mapX(current.endXMm), dimensionY),
          Offset(mapX(next.startXMm), dimensionY),
          'S=${current.spacingAfterMm.toStringAsFixed(0)}',
        );
      }
      _dimension(
        canvas,
        Offset(mapX(last.endXMm), dimensionY),
        Offset(x + width, dimensionY),
        'M_R=${input.rightMarginMm.toStringAsFixed(0)}',
      );
    }
    _dimension(
      canvas,
      Offset(x, dimensionY + 22),
      Offset(x + width, dimensionY + 22),
      'BLOCK LENGTH L = ${input.lengthMm.toStringAsFixed(0)} mm '
      '(REQUIRED ${design.minimumRequiredLengthMm.toStringAsFixed(1)} mm)',
      size: 9,
    );
    _dimension(
      canvas,
      Offset(x - 24, y),
      Offset(x - 24, y + height),
      'W = ${input.widthMm.toStringAsFixed(0)} mm',
      vertical: true,
    );
  }

  void _drawLongitudinalView(Canvas canvas) {
    const x = 75.0;
    const y = 368.0;
    const width = 660.0;
    const height = 136.0;
    final scaleLength =
        width / math.max(input.lengthMm, design.minimumRequiredLengthMm);
    final scaleThickness = height / input.thicknessMm;

    _drawText(
      canvas,
      'VIEW B — LONGITUDINAL ELEVATION (THROUGH-WALL HEIGHTS & DEPTHS)',
      34,
      352,
      size: 11,
      weight: FontWeight.w800,
    );
    _drawRect(
      canvas,
      const Rect.fromLTWH(x, y, width, height),
      const Color(0xFFF8FAFC),
      _ink,
      2,
    );
    canvas.save();
    canvas.clipRect(const Rect.fromLTWH(x, y, width, height));
    for (var hatchX = x - height; hatchX < x + width; hatchX += 12) {
      _drawLine(
        canvas,
        Offset(hatchX, y + height),
        Offset(hatchX + height, y),
        color: const Color(0xFFE2E8F0),
        width: 0.7,
      );
    }
    canvas.restore();
    _drawRect(
      canvas,
      const Rect.fromLTWH(x, y, width, height),
      Colors.white.withValues(alpha: 0.68),
      _ink,
      1.2,
    );
    _drawText(
      canvas,
      'OD TOP SURFACE (Z = 0.0 mm)',
      x + 6,
      y - 5,
      color: _muted,
      size: 8.5,
      weight: FontWeight.w700,
    );
    _drawText(
      canvas,
      'ID BOTTOM SURFACE (Z = T = ${input.thicknessMm.toStringAsFixed(1)} mm)',
      x + 6,
      y + height + 13,
      color: _muted,
      size: 8.5,
      weight: FontWeight.w700,
    );

    for (final flaw in design.placedFlaws) {
      final centerX = x + flaw.centerXMm * scaleLength;
      final flawHeightPx = math.max(
        10.0,
        math.min(height * 0.42, flaw.heightMm * scaleThickness),
      );
      final yTop =
          y +
          (flaw.depthFromOdMm * scaleThickness)
              .clamp(0.0, height - flawHeightPx)
              .toDouble();
      final flawWidth = math.max(12.0, flaw.lengthMm * scaleLength);
      final color = _flawColor(flaw.type);
      if (flaw.type == ValidationBlockFlawType.subsurface) {
        _drawOval(
          canvas,
          Rect.fromCenter(
            center: Offset(centerX, yTop + flawHeightPx / 2),
            width: flawWidth,
            height: flawHeightPx,
          ),
          color,
          const Color(0xFF064E3B),
        );
        _drawLine(
          canvas,
          Offset(centerX, y),
          Offset(centerX, yTop),
          color: const Color(0xFF047857),
          dash: true,
        );
        _drawText(
          canvas,
          '${flaw.id}: h=${flaw.heightMm.toStringAsFixed(2)}',
          centerX,
          yTop + flawHeightPx + 11,
          color: const Color(0xFF065F46),
          size: 8.5,
          weight: FontWeight.w800,
          align: TextAlign.center,
        );
      } else {
        final flawY = flaw.type == ValidationBlockFlawType.od
            ? y
            : y + height - flawHeightPx;
        _drawRect(
          canvas,
          Rect.fromLTWH(
            centerX - flawWidth / 2,
            flawY,
            flawWidth,
            flawHeightPx,
          ),
          color.withValues(alpha: 0.88),
          color,
          1.2,
        );
        _drawText(
          canvas,
          '${flaw.id}: h=${flaw.heightMm.toStringAsFixed(2)}',
          centerX,
          flaw.type == ValidationBlockFlawType.od
              ? flawY + flawHeightPx + 12
              : flawY - 5,
          color: color,
          size: 8.5,
          weight: FontWeight.w800,
          align: TextAlign.center,
        );
      }
    }
    _dimension(
      canvas,
      Offset(x - 24, y),
      Offset(x - 24, y + height),
      'T = ${input.thicknessMm.toStringAsFixed(1)} mm',
      vertical: true,
    );
  }

  void _drawGrooveSection(Canvas canvas) {
    final panel = Rect.fromLTWH(765, 62, 450, 483);
    final centerX = panel.left + panel.width / 2;
    const topY = 148.0;
    const drawingHeight = 195.0;
    final bottomY = topY + drawingHeight;
    final thicknessScale = drawingHeight / input.thicknessMm;
    final grooveScaleX = math.min(
      7.5,
      math.max(
        3.2,
        (panel.width - 150) / math.max(design.groove.odWidthMm, 22),
      ),
    );
    final groove = design.groove;
    final fillBottomY = topY + groove.fillHeightMm * thicknessScale;
    final hotPassBottomY =
        fillBottomY + groove.hotPassHeightMm * thicknessScale;
    final leftOdX = centerX - groove.leftOdHalfWidthMm * grooveScaleX;
    final rightOdX = centerX + groove.rightOdHalfWidthMm * grooveScaleX;
    final leftHpX = centerX - groove.leftHotPassHalfWidthMm * grooveScaleX;
    final rightHpX = centerX + groove.rightHotPassHalfWidthMm * grooveScaleX;
    final leftRootX = centerX - groove.leftRootHalfWidthMm * grooveScaleX;
    final rightRootX = centerX + groove.rightRootHalfWidthMm * grooveScaleX;

    _drawRect(canvas, panel, Colors.white, _ink, 1.5);
    _drawText(
      canvas,
      'VIEW C — CUSTOM WELD GROOVE & FLAW SECTION',
      panel.left + 12,
      panel.top + 20,
      size: 10.5,
      weight: FontWeight.w800,
      maxWidth: panel.width - 24,
    );
    _drawText(
      canvas,
      '${_grooveLabel()} COMPOUND BEVEL | SCAN ACCESS: LEFT (NEAR)',
      panel.left + 12,
      panel.top + 35,
      color: _muted,
      size: 8.5,
      weight: FontWeight.w700,
      maxWidth: panel.width - 24,
    );

    _drawRect(
      canvas,
      Rect.fromLTWH(panel.left + 36, topY - 24, 38, 24),
      _blue,
      const Color(0xFF1E3A8A),
      1.4,
    );
    _drawText(
      canvas,
      'PAUT',
      panel.left + 55,
      topY - 9,
      color: Colors.white,
      size: 8,
      weight: FontWeight.w800,
      align: TextAlign.center,
    );
    _drawLine(
      canvas,
      Offset(panel.left + 64, topY),
      Offset(centerX + 12, bottomY),
      color: const Color(0xFF3B82F6),
      dash: true,
    );

    final leftMetal = Path()
      ..moveTo(panel.left + 24, topY)
      ..lineTo(leftOdX, topY)
      ..lineTo(leftHpX, fillBottomY)
      ..lineTo(leftRootX, hotPassBottomY)
      ..lineTo(leftRootX, bottomY)
      ..lineTo(panel.left + 24, bottomY)
      ..close();
    final rightMetal = Path()
      ..moveTo(panel.right - 24, topY)
      ..lineTo(rightOdX, topY)
      ..lineTo(rightHpX, fillBottomY)
      ..lineTo(rightRootX, hotPassBottomY)
      ..lineTo(rightRootX, bottomY)
      ..lineTo(panel.right - 24, bottomY)
      ..close();
    _drawPath(canvas, leftMetal, const Color(0xFFF1F5F9), _ink, 1.5);
    _drawPath(canvas, rightMetal, const Color(0xFFF1F5F9), _ink, 1.5);

    final weld = Path()
      ..moveTo(leftOdX, topY)
      ..lineTo(rightOdX, topY)
      ..lineTo(rightHpX, fillBottomY)
      ..lineTo(rightRootX, hotPassBottomY)
      ..lineTo(rightRootX, bottomY)
      ..lineTo(leftRootX, bottomY)
      ..lineTo(leftRootX, hotPassBottomY)
      ..lineTo(leftHpX, fillBottomY)
      ..close();
    _drawPath(canvas, weld, const Color(0xFFDCE6F1), _ink, 1.4);
    _drawLine(
      canvas,
      Offset(leftHpX, fillBottomY),
      Offset(rightHpX, fillBottomY),
      color: const Color(0xFF64748B),
      dash: true,
    );
    _drawLine(
      canvas,
      Offset(leftRootX, hotPassBottomY),
      Offset(rightRootX, hotPassBottomY),
      color: const Color(0xFF64748B),
      dash: true,
    );

    final capPeak = math.min(22.0, groove.capHeightMm * thicknessScale);
    final cap = Path()
      ..moveTo(leftOdX - 4, topY)
      ..quadraticBezierTo(centerX, topY - capPeak * 1.6, rightOdX + 4, topY);
    canvas.drawPath(
      cap,
      Paint()
        ..color = _steel
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      cap,
      Paint()
        ..color = _ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    final penetration = math.min(16.0, groove.idPenetrationMm * thicknessScale);
    final root = Path()
      ..moveTo(leftRootX - 3, bottomY)
      ..quadraticBezierTo(
        centerX,
        bottomY + penetration * 1.6,
        rightRootX + 3,
        bottomY,
      );
    canvas.drawPath(
      root,
      Paint()
        ..color = _steel
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      root,
      Paint()
        ..color = _ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    _drawLine(
      canvas,
      Offset(centerX, topY - 28),
      Offset(centerX, bottomY + 34),
      color: _ink,
      dash: true,
    );

    _dimension(
      canvas,
      Offset(leftOdX, topY - 22),
      Offset(rightOdX, topY - 22),
      'W_OD = ${groove.odWidthMm.toStringAsFixed(1)} mm',
      size: 8.5,
    );
    _dimension(
      canvas,
      Offset(leftRootX, bottomY + 22),
      Offset(rightRootX, bottomY + 22),
      'ROOT GAP g = ${groove.rootGapMm.toStringAsFixed(1)} mm',
      size: 8.5,
    );

    for (var index = 0; index < design.placedFlaws.length; index++) {
      _drawGrooveFlaw(
        canvas,
        design.placedFlaws[index],
        index,
        centerX,
        topY,
        bottomY,
        thicknessScale,
        grooveScaleX,
        groove,
        leftOdX,
        rightOdX,
        leftRootX,
        rightRootX,
      );
    }
    _drawText(
      canvas,
      'Fill ${groove.fillHeightMm.toStringAsFixed(1)} mm  |  '
      'HP ${groove.hotPassHeightMm.toStringAsFixed(1)} mm  |  '
      'Root ${groove.rootFaceHeightMm.toStringAsFixed(1)} mm',
      centerX,
      panel.bottom - 97,
      size: 8,
      weight: FontWeight.w700,
      align: TextAlign.center,
      maxWidth: panel.width - 36,
    );
    _drawText(
      canvas,
      'HP L/R ${groove.leftHotPassAngleDegrees.toStringAsFixed(1)}° / '
      '${groove.rightHotPassAngleDegrees.toStringAsFixed(1)}° | '
      'Fill L/R ${groove.leftFillAngleDegrees.toStringAsFixed(1)}° / '
      '${groove.rightFillAngleDegrees.toStringAsFixed(1)}°',
      centerX,
      panel.bottom - 82,
      color: _muted,
      size: 7.5,
      weight: FontWeight.w700,
      align: TextAlign.center,
      maxWidth: panel.width - 36,
    );
    _drawText(
      canvas,
      input.geometry == ValidationBlockGeometry.pipe
          ? 'CURVED PIPE: OD ${input.pipeOutsideDiameterMm.toStringAsFixed(1)} mm'
          : 'FLAT PLATE BUTT WELDMENT',
      centerX,
      panel.bottom - 12,
      color: const Color(0xFF1E3A8A),
      size: 8.5,
      weight: FontWeight.w800,
      align: TextAlign.center,
      maxWidth: panel.width - 28,
    );
  }

  void _drawGrooveFlaw(
    Canvas canvas,
    ValidationBlockPlacedFlaw flaw,
    int index,
    double centerX,
    double topY,
    double bottomY,
    double thicknessScale,
    double grooveScaleX,
    ValidationBlockGroove groove,
    double leftOdX,
    double rightOdX,
    double leftRootX,
    double rightRootX,
  ) {
    final yTop = topY + flaw.depthFromOdMm * thicknessScale;
    final flawHeightPx = math.max(8.0, flaw.heightMm * thicknessScale);
    final yBottom = math.min(bottomY, yTop + flawHeightPx);
    final isLeft = flaw.side != ValidationBlockGrooveSide.far;

    double bevelX(double depth, bool left) {
      final fromId = input.thicknessMm - depth;
      var halfWidth = groove.rootGapMm / 2;
      if (fromId > groove.rootFaceHeightMm) {
        final hpDistance = math.min(
          groove.hotPassHeightMm,
          fromId - groove.rootFaceHeightMm,
        );
        final fillDistance = math.max(
          0.0,
          fromId - groove.rootFaceHeightMm - groove.hotPassHeightMm,
        );
        final hpAngle = left
            ? groove.leftHotPassAngleDegrees
            : groove.rightHotPassAngleDegrees;
        final fillAngle = left
            ? groove.leftFillAngleDegrees
            : groove.rightFillAngleDegrees;
        halfWidth +=
            hpDistance * math.tan(hpAngle * math.pi / 180) +
            fillDistance * math.tan(fillAngle * math.pi / 180);
      }
      return left
          ? centerX - halfWidth * grooveScaleX
          : centerX + halfWidth * grooveScaleX;
    }

    switch (flaw.type) {
      case ValidationBlockFlawType.od:
        final topX = isLeft ? leftOdX : rightOdX;
        final bottomX = bevelX(flaw.heightMm, isLeft);
        _drawLine(
          canvas,
          Offset(topX, topY),
          Offset(bottomX, topY + flawHeightPx),
          color: _red,
          width: 3.5,
        );
        _drawText(
          canvas,
          '${flaw.id} OD',
          isLeft ? topX - 8 : topX + 8,
          topY + 13 + (index % 2) * 10,
          color: const Color(0xFF991B1B),
          size: 8,
          weight: FontWeight.w800,
          align: isLeft ? TextAlign.right : TextAlign.left,
          maxWidth: 84,
        );
      case ValidationBlockFlawType.id:
        final bottomX = isLeft ? leftRootX : rightRootX;
        final upperX = bevelX(input.thicknessMm - flaw.heightMm, isLeft);
        _drawLine(
          canvas,
          Offset(bottomX, bottomY),
          Offset(upperX, bottomY - flawHeightPx),
          color: const Color(0xFF1D4ED8),
          width: 3.5,
        );
        _drawText(
          canvas,
          '${flaw.id} ID',
          isLeft ? bottomX - 8 : bottomX + 8,
          bottomY - 7 - (index % 2) * 10,
          color: const Color(0xFF1E3A8A),
          size: 8,
          weight: FontWeight.w800,
          align: isLeft ? TextAlign.right : TextAlign.left,
          maxWidth: 84,
        );
      case ValidationBlockFlawType.subsurface:
        final sideX = switch (flaw.side) {
          ValidationBlockGrooveSide.near =>
            bevelX(flaw.depthFromOdMm + flaw.heightMm / 2, true) + 4,
          ValidationBlockGrooveSide.far =>
            bevelX(flaw.depthFromOdMm + flaw.heightMm / 2, false) - 4,
          ValidationBlockGrooveSide.centerline => centerX,
        };
        _drawOval(
          canvas,
          Rect.fromCenter(
            center: Offset(sideX, (yTop + yBottom) / 2),
            width: 10,
            height: math.max(8.0, flawHeightPx),
          ),
          _green,
          const Color(0xFF064E3B),
        );
        _drawText(
          canvas,
          '${flaw.id} Z=${flaw.depthFromOdMm.toStringAsFixed(1)}',
          flaw.side == ValidationBlockGrooveSide.near ? sideX - 9 : sideX + 9,
          (yTop + yBottom) / 2 + 3,
          color: const Color(0xFF065F46),
          size: 7.5,
          weight: FontWeight.w800,
          align: flaw.side == ValidationBlockGrooveSide.near
              ? TextAlign.right
              : TextAlign.left,
          maxWidth: 90,
        );
    }
  }

  void _drawScheduleAndNotes(Canvas canvas) {
    const x = 28.0;
    const width = 725.0;
    _drawRect(canvas, const Rect.fromLTWH(x, 566, width, 26), _ink);
    _drawText(
      canvas,
      'VALIDATION BLOCK DEFECT SCHEDULE (${design.placedFlaws.length} DEFECTS)',
      x + 10,
      583,
      color: Colors.white,
      size: 10,
      weight: FontWeight.w800,
    );
    _drawRect(canvas, const Rect.fromLTWH(x, 592, width, 26), _steel, _ink);
    const headers = [
      ('ID', 38.0),
      ('TYPE / DEPTH', 85.0),
      ('SIDE', 208.0),
      ('HEIGHT', 298.0),
      ('LENGTH', 372.0),
      ('AXIAL POS.', 448.0),
      ('LIGAMENT / PROXIMITY', 536.0),
    ];
    for (final (label, left) in headers) {
      _drawText(
        canvas,
        label,
        left,
        609,
        size: 8.5,
        weight: FontWeight.w800,
        maxWidth: 200,
      );
    }

    for (var index = 0; index < design.placedFlaws.length; index++) {
      final flaw = design.placedFlaws[index];
      final rowY = 618.0 + index * 24;
      _drawRect(
        canvas,
        Rect.fromLTWH(x, rowY, width, 24),
        index.isEven ? const Color(0xFFF8FAFC) : Colors.white,
        _line,
        0.8,
      );
      final type = switch (flaw.type) {
        ValidationBlockFlawType.od => 'OD Surface',
        ValidationBlockFlawType.subsurface => 'Subsurface',
        ValidationBlockFlawType.id => 'ID Root/Surf',
      };
      final side = switch (flaw.side) {
        ValidationBlockGrooveSide.near => 'Near (Scan)',
        ValidationBlockGrooveSide.centerline => 'Centerline',
        ValidationBlockGrooveSide.far => 'Far (Opp.)',
      };
      final ligament = flaw.type == ValidationBlockFlawType.subsurface
          ? 'OD ${flaw.odLigamentMm.toStringAsFixed(1)}, '
                'ID ${flaw.idLigamentMm.toStringAsFixed(1)} '
                '(${flaw.ligamentIsValid ? 'OK' : 'WARN'})'
          : 'Surface (S=0.0)';
      final cells = [
        (flaw.id, 38.0, 42.0),
        (type, 85.0, 120.0),
        (side, 208.0, 86.0),
        ('${flaw.heightMm.toStringAsFixed(2)} mm', 298.0, 72.0),
        ('${flaw.lengthMm.toStringAsFixed(2)} mm', 372.0, 74.0),
        (
          '${flaw.startXMm.toStringAsFixed(0)}–${flaw.endXMm.toStringAsFixed(0)}',
          448.0,
          88.0,
        ),
        (ligament, 536.0, 210.0),
      ];
      for (final (text, left, maxWidth) in cells) {
        _drawText(
          canvas,
          text,
          left,
          rowY + 16,
          size: 8,
          weight: FontWeight.w600,
          maxWidth: maxWidth,
        );
      }
    }

    const notesY = 772.0;
    _drawRect(
      canvas,
      const Rect.fromLTWH(x, notesY, width, 156),
      const Color(0xFFF8FAFC),
      const Color(0xFF94A3B8),
    );
    _drawText(
      canvas,
      'DESIGN NOTES',
      x + 10,
      notesY + 18,
      size: 9.5,
      weight: FontWeight.w800,
    );
    const notes = [
      '1. Reflector dimensions and placements reflect the selected inputs.',
      '2. Confirm material, heat treatment, access, geometry, and dimensions with engineering.',
      '3. Subsurface ligaments are shown for discussion; review all proximity warnings.',
      '4. Confirm flaw size, spacing, bevels, tolerances, and scan surface before release.',
      '5. Record the drawing revision and reviewer in the title block.',
    ];
    for (var index = 0; index < notes.length; index++) {
      _drawText(
        canvas,
        notes[index],
        x + 10,
        notesY + 36 + index * 20,
        color: _muted,
        size: 8.2,
        weight: FontWeight.w600,
        maxWidth: width - 20,
      );
    }
  }

  void _drawTitleBlock(Canvas canvas) {
    const rect = Rect.fromLTWH(765, 566, 450, 362);
    _drawRect(canvas, rect, Colors.white, _ink, 2);
    for (final y in [604.0, 646.0, 688.0, 730.0, 772.0, 814.0, 868.0]) {
      _drawLine(
        canvas,
        Offset(rect.left, y),
        Offset(rect.right, y),
        color: _ink,
      );
    }
    _drawLine(
      canvas,
      const Offset(990, 604),
      const Offset(990, 814),
      color: _ink,
    );
    _drawText(
      canvas,
      'NDT ENGINEERING SUITE — VALIDATION BLOCK CAD',
      778,
      590,
      size: 10.5,
      weight: FontWeight.w800,
      maxWidth: 420,
    );

    _titleValue(canvas, 'BLOCK ID', blockId, 778, 1002, 619, 636);
    _titleValue(canvas, 'DRAWING NO.', drawingNumber, 1002, 1210, 619, 636);
    _titleValue(
      canvas,
      'GOVERNING CODE',
      switch (input.code) {
        FlawEvaluationMode.b31_1 => 'ASME B31.1 App. O',
        FlawEvaluationMode.b31_3 => 'ASME B31.3 App. R',
        FlawEvaluationMode.div2 => 'ASME Sec. VIII Div. 2',
        FlawEvaluationMode.api650 => 'API 650 Annex U',
      },
      778,
      1002,
      661,
      678,
    );
    _titleValue(
      canvas,
      'ACCESS / DEFECTS',
      _accessLabel(),
      1002,
      1210,
      661,
      678,
    );
    _titleValue(
      canvas,
      'BLOCK SIZE (L × W × T)',
      '${input.lengthMm.toStringAsFixed(0)} × '
          '${input.widthMm.toStringAsFixed(0)} × '
          '${input.thicknessMm.toStringAsFixed(1)} mm',
      778,
      1002,
      703,
      720,
    );
    _titleValue(
      canvas,
      'GEOMETRY',
      input.geometry == ValidationBlockGeometry.pipe
          ? 'Pipe OD ${input.pipeOutsideDiameterMm.toStringAsFixed(1)} mm'
          : 'Flat Plate',
      1002,
      1210,
      703,
      720,
    );
    _titleValue(canvas, 'GROOVE TYPE', _grooveLabel(), 778, 1002, 745, 762);
    _titleValue(
      canvas,
      'FLAW SCALING',
      '${input.flawScalePercent}% of prototype size',
      1002,
      1210,
      745,
      762,
    );
    _titleValue(
      canvas,
      'EDGE MARGINS',
      '${input.leftMarginMm.toStringAsFixed(0)} / '
          '${input.rightMarginMm.toStringAsFixed(0)} mm',
      778,
      1002,
      787,
      804,
    );
    _titleValue(
      canvas,
      'REQUIRED LENGTH',
      '${design.minimumRequiredLengthMm.toStringAsFixed(1)} mm',
      1002,
      1210,
      787,
      804,
    );
    _drawText(
      canvas,
      'MATERIAL SPECIFICATION',
      778,
      829,
      color: _muted,
      size: 8,
    );
    _drawText(
      canvas,
      materialSpecification,
      778,
      850,
      size: 10,
      weight: FontWeight.w800,
      maxWidth: 420,
    );
    _drawText(canvas, 'PREPARED BY', 778, 885, color: _muted, size: 8);
    _drawText(
      canvas,
      preparedBy,
      778,
      908,
      size: 10,
      weight: FontWeight.w800,
      maxWidth: 420,
    );
  }

  void _titleValue(
    Canvas canvas,
    String leftLabel,
    String leftValue,
    double leftX,
    double rightX,
    double labelY,
    double valueY,
  ) {
    _drawText(canvas, leftLabel, leftX, labelY, color: _muted, size: 8);
    _drawText(
      canvas,
      leftValue,
      leftX,
      valueY,
      size: 9,
      weight: FontWeight.w800,
      maxWidth: rightX - leftX - 12,
    );
  }

  void _dimension(
    Canvas canvas,
    Offset start,
    Offset end,
    String label, {
    bool vertical = false,
    double size = 8,
  }) {
    _drawLine(canvas, start, end, color: _ink, width: 0.9);
    _drawTick(canvas, start, end);
    _drawTick(canvas, end, start);
    if (vertical) {
      _drawText(
        canvas,
        label,
        start.dx - 8,
        (start.dy + end.dy) / 2,
        color: _ink,
        size: size,
        weight: FontWeight.w800,
        align: TextAlign.center,
        rotation: -math.pi / 2,
      );
    } else {
      _drawText(
        canvas,
        label,
        (start.dx + end.dx) / 2,
        start.dy - 4,
        color: _ink,
        size: size,
        weight: FontWeight.w800,
        align: TextAlign.center,
        maxWidth: math.max(25, (end.dx - start.dx).abs()),
      );
    }
  }

  void _drawTick(Canvas canvas, Offset point, Offset other) {
    final difference = other - point;
    if (difference.distance == 0) return;
    final unit = difference / difference.distance;
    const arrowLength = 4.0;
    const angle = 0.55;
    final first = Offset(
      point.dx +
          unit.dx * arrowLength * math.cos(angle) -
          unit.dy * arrowLength * math.sin(angle),
      point.dy +
          unit.dx * arrowLength * math.sin(angle) +
          unit.dy * arrowLength * math.cos(angle),
    );
    final second = Offset(
      point.dx +
          unit.dx * arrowLength * math.cos(angle) +
          unit.dy * arrowLength * math.sin(angle),
      point.dy -
          unit.dx * arrowLength * math.sin(angle) +
          unit.dy * arrowLength * math.cos(angle),
    );
    _drawLine(canvas, point, first, color: _ink, width: 0.9);
    _drawLine(canvas, point, second, color: _ink, width: 0.9);
  }

  void _drawRect(
    Canvas canvas,
    Rect rect,
    Color fill, [
    Color? stroke,
    double strokeWidth = 1,
  ]) {
    canvas.drawRect(rect, Paint()..color = fill);
    if (stroke != null) {
      canvas.drawRect(
        rect,
        Paint()
          ..color = stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth,
      );
    }
  }

  void _drawOval(Canvas canvas, Rect rect, Color fill, Color stroke) {
    canvas.drawOval(rect, Paint()..color = fill);
    canvas.drawOval(
      rect,
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  void _drawPath(
    Canvas canvas,
    Path path,
    Color fill,
    Color stroke,
    double strokeWidth,
  ) {
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );
  }

  void _drawLine(
    Canvas canvas,
    Offset start,
    Offset end, {
    required Color color,
    double width = 1,
    bool dash = false,
  }) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = width;
    if (!dash) {
      canvas.drawLine(start, end, paint);
      return;
    }
    final difference = end - start;
    final distance = difference.distance;
    if (distance == 0) return;
    final direction = difference / distance;
    const dashLength = 4.0;
    const gapLength = 3.0;
    for (
      var offset = 0.0;
      offset < distance;
      offset += dashLength + gapLength
    ) {
      final segmentEnd = math.min(offset + dashLength, distance);
      canvas.drawLine(
        start + direction * offset,
        start + direction * segmentEnd,
        paint,
      );
    }
  }

  void _drawText(
    Canvas canvas,
    String text,
    double x,
    double baselineY, {
    Color color = _ink,
    double size = 9,
    FontWeight weight = FontWeight.w500,
    TextAlign align = TextAlign.left,
    double? maxWidth,
    double rotation = 0,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: weight,
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: align,
      maxLines: 2,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth ?? 600);
    canvas.save();
    if (rotation != 0) {
      canvas.translate(x, baselineY);
      canvas.rotate(rotation);
      painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
    } else {
      final drawX = switch (align) {
        TextAlign.center => x - painter.width / 2,
        TextAlign.right => x - painter.width,
        _ => x,
      };
      painter.paint(canvas, Offset(drawX, baselineY - painter.height));
    }
    canvas.restore();
  }

  Color _flawColor(ValidationBlockFlawType type) => switch (type) {
    ValidationBlockFlawType.od => _red,
    ValidationBlockFlawType.subsurface => _green,
    ValidationBlockFlawType.id => const Color(0xFF1D4ED8),
  };

  String _flawTypeLabel(ValidationBlockFlawType type) => switch (type) {
    ValidationBlockFlawType.od => 'OD',
    ValidationBlockFlawType.subsurface => 'SUB',
    ValidationBlockFlawType.id => 'ID',
  };

  String _sideLabel(ValidationBlockGrooveSide side) => switch (side) {
    ValidationBlockGrooveSide.near => 'NEAR',
    ValidationBlockGrooveSide.centerline => 'CENTER',
    ValidationBlockGrooveSide.far => 'FAR',
  };

  String _accessLabel() => input.access == ValidationBlockAccess.oneSide
      ? 'ONE-SIDE ACCESS • ${design.placedFlaws.length} DEFECTS'
      : 'TWO-SIDE ACCESS • ${design.placedFlaws.length} DEFECTS';

  String _grooveLabel() =>
      input.groove.symmetry == ValidationBlockGrooveSymmetry.symmetric
      ? 'SYMMETRICAL'
      : 'ASYMMETRICAL';

  @override
  bool shouldRepaint(covariant ValidationBlockDrawingPainter oldDelegate) =>
      oldDelegate.design != design ||
      oldDelegate.input != input ||
      oldDelegate.blockId != blockId ||
      oldDelegate.drawingNumber != drawingNumber ||
      oldDelegate.materialSpecification != materialSpecification ||
      oldDelegate.preparedBy != preparedBy;
}
