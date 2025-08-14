import 'package:flutter/material.dart';
import 'package:neod_assi/models/range_section_model.dart';

class VerticalRangeBar extends StatelessWidget {
  final List<RangeSectionModel> sections;
  final double value;

  const VerticalRangeBar({
    super.key,
    required this.sections,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    if (sections.isEmpty) {
      return const Center(child: Text("No data"));
    }

    // Find min and max from all sections
    double min = double.maxFinite;
    double max = -double.maxFinite;
    for (final s in sections) {
      final (start, end) = _parseRange(s.range);
      if (start < min) min = start;
      if (end > max) max = end;
    }
    final total = (max - min) < 1e-9 ? 1.0 : (max - min);

    double yFor(double v, double height) {
      final t = ((v - min) / total).clamp(0.0, 1.0);
      return t * height;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final barHeight = constraints.maxHeight;
        const barWidth = 30.0;
        const labelWidth = 60.0;
        const labelMargin = 10.0;
        const pillMeaningWidth = 110.0;
        const leftLabelOffset = 72.0;
        const labelFontSize = 12.0;
        const pillHeight = 20.0;

        // Calculate total content width to center
        final totalWidth = leftLabelOffset +
            barWidth +
            labelMargin +
            labelWidth +
            pillMeaningWidth;

        // Calculate horizontal offset to center content inside available width
        final horizontalOffset = (constraints.maxWidth - totalWidth) / 2;
        final offsetLeft = horizontalOffset < 0 ? 0 : horizontalOffset;

        final children = <Widget>[];

        // Draw the bar and all range colors (gapless)
        children.add(Positioned(
          left: offsetLeft + leftLabelOffset,
          top: 0,
          width: barWidth,
          height: barHeight,
          child: CustomPaint(
            size: Size(barWidth, barHeight),
            painter: _RangeBarPainter(
              sections: sections,
              min: min,
              max: max,
            ),
          ),
        ));

        // Draw range labels
        for (int i = 0; i < sections.length; i++) {
          final s = sections[i];
          final (start, end) = _parseRange(s.range);
          final topY = yFor(start, barHeight);
          final bottomY = yFor(end, barHeight);
          final labelY = (topY + bottomY) / 2;
          final isLeft = i.isEven;

          final rangeLabel =
              "${start.toStringAsFixed(start % 1 == 0 ? 0 : 1)}-${end.toStringAsFixed(end % 1 == 0 ? 0 : 1)}";

          children.add(Positioned(
            left: isLeft
                ? offsetLeft.toDouble()
                : offsetLeft + leftLabelOffset + barWidth + labelMargin,
            top: labelY.clamp(0, barHeight).toDouble(),
            width: labelWidth,
            child: Align(
              alignment: isLeft ? Alignment.centerRight : Alignment.centerLeft,
              child: Text(
                rangeLabel,
                style: const TextStyle(fontSize: labelFontSize),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ));
        }

        // Draw moving value pill
        final pillY = yFor(value, barHeight) - pillHeight / 2;
        children.add(Positioned(
          left: offsetLeft + leftLabelOffset + (barWidth - 50) / 2,
          top: pillY.clamp(0, barHeight - pillHeight),
          width: 50,
          height: pillHeight,
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              value.toStringAsFixed(value % 1 == 0 ? 0 : 1),
              style: const TextStyle(color: Colors.white, fontSize: 11),
            ),
          ),
        ));

        // Meaning label next to pill
        final meaning = _meaningForValue(sections, value);
        if (meaning != null && meaning.isNotEmpty) {
          children.add(Positioned(
            left: offsetLeft +
                leftLabelOffset +
                barWidth +
                labelMargin +
                labelWidth -
                5,
            // slightly shift left for better overlap alignment
            top: pillY.clamp(0, barHeight - 20),
            width: pillMeaningWidth,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                meaning,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 11),
              ),
            ),
          ));
        }

        return Stack(children: children);
      },
    );
  }

  // Parse a "start-end" range string
  (double, double) _parseRange(String range) {
    final parts = range.split('-');
    if (parts.length != 2) return (0, 0);
    final a = double.tryParse(parts[0].trim()) ?? 0;
    final b = double.tryParse(parts[1].trim()) ?? 0;
    return a <= b ? (a, b) : (b, a);
  }

  // Get meaning for a specific value
  String? _meaningForValue(List<RangeSectionModel> secs, double v) {
    for (final s in secs) {
      final (start, end) = _parseRange(s.range);
      if (v >= start && v <= end) return s.meaning;
    }
    return null;
  }
}

class _RangeBarPainter extends CustomPainter {
  final List<RangeSectionModel> sections;
  final double min;
  final double max;

  _RangeBarPainter({
    required this.sections,
    required this.min,
    required this.max,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (sections.isEmpty) return;

    // Clip entire bar as a rounded capsule
    final rrect = RRect.fromLTRBR(
      0,
      0,
      size.width,
      size.height,
      Radius.circular(size.width / 2),
    );
    canvas.save();
    canvas.clipRRect(rrect);

    // Sort so painting order is consistent (bottom to top)
    final sorted = [...sections]..sort((a, b) {
        final aStart = _parseRange(a.range).$1;
        final bStart = _parseRange(b.range).$1;
        return aStart.compareTo(bStart);
      });

    double yFor(double v) {
      final t = ((v - min) / (max - min)).clamp(0.0, 1.0);
      return t * size.height;
    }

    // Paint each section as solid
    for (final s in sorted) {
      final (start, end) = _parseRange(s.range);
      final top = yFor(end);
      final bottom = yFor(start);
      canvas.drawRect(
        Rect.fromLTRB(0, top, size.width, bottom),
        Paint()..color = _parseHexColor(s.color),
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RangeBarPainter oldDelegate) {
    return oldDelegate.sections != sections ||
        oldDelegate.min != min ||
        oldDelegate.max != max;
  }

  (double, double) _parseRange(String range) {
    final parts = range.split('-');
    if (parts.length != 2) return (0, 0);
    final a = double.tryParse(parts[0].trim()) ?? 0;
    final b = double.tryParse(parts[1].trim()) ?? 0;
    return a <= b ? (a, b) : (b, a);
  }

  Color _parseHexColor(String hex) {
    final h = hex.startsWith('#') ? hex.substring(1) : hex;
    final v = h.length == 6 ? 'FF$h' : h;
    return Color(int.parse(v, radix: 16));
  }
}
