// lib/core/models/monthly_revenue.dart
class MonthlyRevenue {
  final String month;
  final double revenue;

  MonthlyRevenue({required this.month, required this.revenue});

  factory MonthlyRevenue.fromMap(Map<String, dynamic> map) {
    return MonthlyRevenue(
      month: map['month'] as String,
      revenue: (map['amount'] as num).toDouble(),
    );
  }
}
