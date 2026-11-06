/// Lightweight formatting helpers without third-party dependencies (no intl).
class AppFormat {
  /// Formats an integer amount with Indian rupee symbol and comma separation (e.g. ₹1,499)
  static String currency(int amount) {
    if (amount < 0) return '-₹${currency(-amount).substring(1)}';
    final str = amount.toString();
    if (str.length <= 3) {
      return '₹$str';
    }

    // Indian numbering format: last 3 digits, then groups of 2
    final lastThree = str.substring(str.length - 3);
    final remaining = str.substring(0, str.length - 3);

    final buffer = StringBuffer();
    for (int i = 0; i < remaining.length; i++) {
      if (i > 0 && (remaining.length - i) % 2 == 0) {
        buffer.write(',');
      }
      buffer.write(remaining[i]);
    }
    buffer.write(',$lastThree');
    return '₹${buffer.toString()}';
  }

  /// Free delivery threshold in INR
  static const int freeDeliveryThreshold = 499;

  /// Standard delivery charge when below threshold
  static const int standardDeliveryFee = 40;

  /// Calculates delivery charge based on subtotal
  static int deliveryFee(int subtotal) {
    if (subtotal == 0) return 0;
    return subtotal >= freeDeliveryThreshold ? 0 : standardDeliveryFee;
  }

  /// Human-readable delivery status text
  static String deliveryText(int price) {
    return price >= freeDeliveryThreshold ? 'Free delivery' : 'Delivery ₹$standardDeliveryFee';
  }

  /// Formats review count: e.g. 1200 -> "1.2K", 92 -> "92"
  static String reviewCount(int count) {
    if (count >= 1000) {
      final double inK = count / 1000.0;
      final formatted = inK.toStringAsFixed(1);
      return '${formatted.endsWith('.0') ? formatted.substring(0, formatted.length - 2) : formatted}K';
    }
    return count.toString();
  }

  /// Formats delivery estimate date: "Delivery by Tue, 10 Nov" (daysAhead = 3)
  static String deliveryEstimate({int daysAhead = 3}) {
    final date = DateTime.now().add(Duration(days: daysAhead));
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final weekday = weekdays[date.weekday - 1];
    final month = months[date.month - 1];
    return 'Delivery by $weekday, ${date.day} $month';
  }
}
