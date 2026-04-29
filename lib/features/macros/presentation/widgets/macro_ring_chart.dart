import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/macro_plan.dart';

class MacroRingChart extends StatelessWidget {
  final MacroPlan plan;
  final DailyMacros? daily;
  final double size;

  const MacroRingChart({
    super.key,
    required this.plan,
    this.daily,
    this.size = 160,
  });

  @override
  Widget build(BuildContext context) {
    final consumed = daily?.caloriesConsumed ?? 0;
    final remaining = (plan.calories - consumed).clamp(0, plan.calories);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: size * 0.32,
              startDegreeOffset: -90,
              sections: daily == null
                  ? _planSections()
                  : _dailySections(consumed),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                daily != null ? '$consumed' : '${plan.calories}',
                style: TextStyle(
                  fontSize: size * 0.16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                'kcal',
                style: TextStyle(
                  fontSize: size * 0.09,
                  color: AppColors.textSecondary,
                ),
              ),
              if (daily != null)
                Text(
                  'de ${plan.calories}',
                  style: TextStyle(
                    fontSize: size * 0.08,
                    color: AppColors.textHint,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _planSections() => [
    PieChartSectionData(
      value: plan.proteinPct,
      color: AppColors.success70,
      radius: 14,
      showTitle: false,
    ),
    PieChartSectionData(
      value: plan.carbsPct,
      color: AppColors.primary90,
      radius: 14,
      showTitle: false,
    ),
    PieChartSectionData(
      value: plan.fatsPct,
      color: AppColors.warningRed70,
      radius: 14,
      showTitle: false,
    ),
  ];

  List<PieChartSectionData> _dailySections(int consumed) {
    if (consumed == 0) {
      return [
        PieChartSectionData(
          value: 1,
          color: AppColors.border,
          radius: 14,
          showTitle: false,
        ),
      ];
    }
    final proteinCal = (daily!.proteinConsumed * 4).toDouble();
    final carbsCal = (daily!.carbsConsumed * 4).toDouble();
    final fatsCal = (daily!.fatsConsumed * 9).toDouble();
    final remaining = (plan.calories - consumed).clamp(0, plan.calories).toDouble();

    return [
      if (proteinCal > 0)
        PieChartSectionData(value: proteinCal, color: AppColors.success70, radius: 14, showTitle: false),
      if (carbsCal > 0)
        PieChartSectionData(value: carbsCal, color: AppColors.primary90, radius: 14, showTitle: false),
      if (fatsCal > 0)
        PieChartSectionData(value: fatsCal, color: AppColors.warningRed50, radius: 14, showTitle: false),
      if (remaining > 0)
        PieChartSectionData(value: remaining, color: AppColors.border, radius: 14, showTitle: false),
    ];
  }
}

// Macro Legend Row
class MacroLegendRow extends StatelessWidget {
  final Color color;
  final String name;
  final int grams;
  final int goal;

  const MacroLegendRow({
    super.key,
    required this.color,
    required this.name,
    required this.grams,
    required this.goal,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (grams / goal).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(name, style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary)),
            ),
            Text(
              '$grams / ${goal}g',
              style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            backgroundColor: AppColors.border,
            valueColor: AlwaysStoppedAnimation(color),
            minHeight: 6,
          ),
        ),
      ],
    );
  }
}

//  Macro Pill (resultado)
class MacroPill extends StatelessWidget {
  final Color color;
  final Color textColor;
  final String label;
  final String value;

  const MacroPill({
    super.key,
    required this.color,
    required this.textColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: textColor)),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11, color: textColor.withValues(alpha: 0.8))),
          ],
        ),
      ),
    );
  }
}