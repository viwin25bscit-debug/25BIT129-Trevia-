/// Display formatters for volumes, areas, percentages, and dates.
abstract final class Formatters {
  /// Formats a liter volume concisely (e.g., `12.5 kL` or `850 L`).
  static String liters(double value) {
    if (value >= 1000) {
      final kiloliters = value / 1000.0;
      return '${kiloliters.toStringAsFixed(kiloliters >= 100 ? 0 : 1)} kL';
    }
    return '${value.round()} L';
  }

  /// Formats a literal liter value with grouping commas (e.g., `12,450 L`).
  static String litersExact(double value) {
    final rounded = value.round().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < rounded.length; i++) {
      final positionFromEnd = rounded.length - i;
      buffer.write(rounded[i]);
      if (positionFromEnd > 1 && positionFromEnd % 3 == 1) {
        buffer.write(',');
      }
    }
    return '${buffer.toString()} L';
  }

  static String area(double value, String symbol) {
    final decimals = value % 1 == 0 ? 0 : 1;
    return '${value.toStringAsFixed(decimals)} $symbol';
  }

  static String coefficient(double value) => value.toStringAsFixed(2);

  static String shortDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final month = months[date.month - 1];
    return '${date.day} $month ${date.year}';
  }
}
