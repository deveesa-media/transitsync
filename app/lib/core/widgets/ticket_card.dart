import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../utils/context_extensions.dart';

/// Outline of a ticket: rounded rectangle with a round notch cut out of the
/// top and bottom edge, [notchOffset] away from the start edge (RTL aware).
class TicketBorder extends ShapeBorder {
  const TicketBorder({
    required this.notchOffset,
    required this.side,
    this.radius = AppSizes.radius,
    this.notchRadius = 12,
  });

  final double notchOffset;
  final BorderSide side;
  final double radius;
  final double notchRadius;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect.deflate(side.width), textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final body = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    final dx = textDirection == TextDirection.rtl
        ? rect.right - notchOffset
        : rect.left + notchOffset;
    final notches = Path()
      ..addOval(
        Rect.fromCircle(center: Offset(dx, rect.top), radius: notchRadius),
      )
      ..addOval(
        Rect.fromCircle(center: Offset(dx, rect.bottom), radius: notchRadius),
      );
    return Path.combine(PathOperation.difference, body, notches);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    final paint = side.toPaint()..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      getOuterPath(rect.deflate(side.width / 2), textDirection: textDirection),
      paint,
    );
  }

  @override
  ShapeBorder scale(double t) => TicketBorder(
    notchOffset: notchOffset * t,
    side: side.scale(t),
    radius: radius * t,
    notchRadius: notchRadius * t,
  );
}

/// A trip shown as a ticket: a yellow "stub" with the big number, a dashed
/// tear line, and the details on the other side.
class TicketCard extends StatelessWidget {
  const TicketCard({
    super.key,
    required this.stub,
    required this.body,
    this.stubWidth = 116,
    this.onTap,
  });

  final Widget stub;
  final Widget body;
  final double stubWidth;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final transit = context.transit;
    final colors = context.colors;
    final shape = TicketBorder(
      notchOffset: stubWidth,
      side: BorderSide(color: transit.outline, width: AppSizes.border),
    );

    final content = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: stubWidth,
            child: Container(
              margin: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Center(child: stub),
            ),
          ),
          SizedBox(
            width: 2,
            child: CustomPaint(
              painter: _DashedLinePainter(color: colors.outline),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: body,
            ),
          ),
        ],
      ),
    );

    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: shape,
        shadows: const [],
      ),
      child: DefaultTextStyle(
        style: context.text.bodyMedium!.copyWith(
          color: context.colors.onSurface,
        ),
        child: Material(
          color: Theme.of(context).cardColor,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: onTap == null
              ? content
              : InkWell(onTap: onTap, child: content),
        ),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    var y = 16.0;
    while (y < size.height - 16) {
      canvas.drawLine(Offset(1, y), Offset(1, y + 6), paint);
      y += 12;
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
