import 'package:flutter/material.dart';

class FinanceRing extends StatelessWidget {
  final double income;
  final double expenses;
  final String centerText;
  const FinanceRing({super.key, required this.income, required this.expenses, required this.centerText});

  @override
  Widget build(BuildContext context) {
    final total = income + expenses;
    final ratio = total == 0 ? 0.0 : income / total;
    return SizedBox(
      width: 158, height: 158,
      child: Stack(alignment: Alignment.center, children: [
        SizedBox(
          width: 158, height: 158,
          child: CircularProgressIndicator(
            value: 1, strokeWidth: 16,
            backgroundColor: Colors.transparent,
            valueColor: AlwaysStoppedAnimation(Theme.of(context).colorScheme.surfaceContainerHighest),
          ),
        ),
        SizedBox(
          width: 158, height: 158,
          child: CircularProgressIndicator(
            value: ratio.clamp(0.0, 1.0),
            strokeWidth: 16,
            strokeCap: StrokeCap.round,
            backgroundColor: Colors.transparent,
            valueColor: const AlwaysStoppedAnimation(Color(0xFFE8742A)),
          ),
        ),
        Column(mainAxisSize: MainAxisSize.min, children: [
          Text('THIS MONTH', style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 5),
          Text(centerText, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        ]),
      ]),
    );
  }
}
