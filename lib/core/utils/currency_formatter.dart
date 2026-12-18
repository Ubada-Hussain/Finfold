class CurrencyFormatter {
  static String format(double amount, {String symbol = 'Rs'}) {
    final isNegative = amount < 0;
    final absAmount = amount.abs();
    final parts = absAmount.toStringAsFixed(0).split('');
    final buffer = StringBuffer();

    int count = 0;
    for (int i = parts.length - 1; i >= 0; i--) {
      buffer.write(parts[i]);
      count++;
      if (count % 3 == 0 && i != 0) {
        buffer.write(',');
      }
    }

    final formattedStr = buffer.toString().split('').reversed.join('');
    final prefix = isNegative ? '- ' : '';
    return '$prefix$symbol $formattedStr';
  }
}
