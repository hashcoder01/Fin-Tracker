import 'dart:math' as math;

import 'package:flutter/material.dart';

class WeeklyBarChart extends StatelessWidget {
  const WeeklyBarChart({super.key, required this.values, required this.textColor, required this.gridColor});
  final List<double> values;
  final Color textColor;
  final Color gridColor;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 135,
        width: double.infinity,
        child: CustomPaint(painter: _WeeklyBarPainter(values, textColor, gridColor)),
      );
}

class _WeeklyBarPainter extends CustomPainter {
  _WeeklyBarPainter(this.values, this.textColor, this.gridColor);
  final List<double> values;
  final Color textColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 25.0;
    const right = 7.0;
    const top = 8.0;
    const bottom = 23.0;
    final chart = Rect.fromLTRB(left, top, size.width - right, size.height - bottom);
    final maxValue = math.max(1.0, values.fold<double>(0, (a, b) => math.max(a, b).toDouble())).toDouble();
    final gridPaint = Paint()..color = gridColor..strokeWidth = 1;
    for (var i = 0; i < 3; i++) {
      final y = chart.top + chart.height * i / 2;
      canvas.drawLine(Offset(chart.left, y), Offset(chart.right, y), gridPaint);
    }
    final labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final barPaint = Paint()..color = const Color(0xFF1671EA);
    final mutedBar = Paint()..color = const Color(0xFF9CC3FA);
    final slot = chart.width / 7;
    for (var i = 0; i < 7; i++) {
      final value = i < values.length ? values[i] : 0.0;
      final barHeight = value == 0 ? 3.0 : (value / maxValue * chart.height).clamp(5.0, chart.height).toDouble();
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(chart.left + slot * i + slot * .25, chart.bottom - barHeight, slot * .5, barHeight),
        const Radius.circular(4),
      );
      canvas.drawRRect(rect, i == DateTime.now().weekday - 1 ? barPaint : mutedBar);
      final painter = TextPainter(text: TextSpan(text: labels[i], style: TextStyle(fontSize: 9, color: textColor)), textDirection: TextDirection.ltr)..layout();
      painter.paint(canvas, Offset(chart.left + slot * i + (slot - painter.width) / 2, chart.bottom + 7));
    }
  }

  @override
  bool shouldRepaint(covariant _WeeklyBarPainter oldDelegate) => oldDelegate.values != values || oldDelegate.textColor != textColor || oldDelegate.gridColor != gridColor;
}

class DonutChart extends StatelessWidget {
  const DonutChart({super.key, required this.values, required this.centerLabel, required this.centerValue, this.size = 150});
  final List<double> values;
  final String centerLabel;
  final String centerValue;
  final double size;

  static const colors = [Color(0xFF1264E8), Color(0xFFE85AB6), Color(0xFFF3B347), Color(0xFF55A5E8), Color(0xFF28A66A), Color(0xFF9B70D6)];

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: Stack(alignment: Alignment.center, children: [
          CustomPaint(size: Size.square(size), painter: _DonutPainter(values, Theme.of(context).dividerColor.withValues(alpha: .35))),
          Column(mainAxisSize: MainAxisSize.min, children: [
            Text(centerValue, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(centerLabel, style: TextStyle(fontSize: 9, color: Theme.of(context).hintColor)),
          ]),
        ]),
      );
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.values, this.trackColor);
  final List<double> values;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2 - 9).toDouble();
    const stroke = 16.0;
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2, false, Paint()..color = trackColor..style = PaintingStyle.stroke..strokeWidth = stroke);
    final total = values.fold<double>(0, (sum, value) => sum + value);
    if (total <= 0) return;
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = values[i] / total * math.pi * 2;
      canvas.drawArc(rect, start, sweep <= .025 ? 0.0 : sweep - .025, false, Paint()..color = DonutChart.colors[i % DonutChart.colors.length]..style = PaintingStyle.stroke..strokeWidth = stroke..strokeCap = StrokeCap.round);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) => oldDelegate.values != values || oldDelegate.trackColor != trackColor;
}

class CompareBars extends StatelessWidget {
  const CompareBars({super.key, required this.incomes, required this.expenses});
  final List<double> incomes;
  final List<double> expenses;

  @override
  Widget build(BuildContext context) {
    final maxValue = math.max(1.0, math.max(incomes.fold<double>(0, (a, b) => math.max(a, b).toDouble()), expenses.fold<double>(0, (a, b) => math.max(a, b).toDouble()))).toDouble();
    return SizedBox(
      height: 146,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(7, (index) {
          final incomeHeight = incomes[index] == 0 ? 3.0 : (incomes[index] / maxValue * 88).toDouble();
          final expenseHeight = expenses[index] == 0 ? 3.0 : (expenses[index] / maxValue * 88).toDouble();
          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SizedBox(height: 100, child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Container(width: 9, height: incomeHeight, decoration: BoxDecoration(color: const Color(0xFF39B978), borderRadius: BorderRadius.circular(4))),
                const SizedBox(width: 4),
                Container(width: 9, height: expenseHeight, decoration: BoxDecoration(color: const Color(0xFFE6505B), borderRadius: BorderRadius.circular(4))),
              ])),
              const SizedBox(height: 7),
              Text(['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][index], style: TextStyle(fontSize: 9, color: Theme.of(context).hintColor)),
            ],
          );
        }),
      ),
    );
  }
}
