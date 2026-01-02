// lib/modules/reports/reports_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:intl/intl.dart';
import '../../../core/models/invoice.dart';
import '../../../providers/invoice_provider.dart';
import '../../../core/widgets/common/custom_appbar.dart';
import '../../../core/widgets/invoice/amount_card.dart';

class ReportsScreen extends StatefulWidget {
  @override
  _ReportsScreenState createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateTimeRange? _selectedDateRange;
  ReportType _selectedReport = ReportType.revenue;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Reports & Analytics',
        actions: [
          IconButton(
            icon: Icon(Icons.download),
            onPressed: _exportReport,
          ),
          IconButton(
            icon: Icon(Icons.filter_alt),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Consumer<InvoiceProvider>(
        builder: (context, provider, child) {
          final stats = provider.getDashboardStats();
          final monthlyData = provider.getMonthlyRevenue();
          
          return SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Report Type Selector
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ReportType.values.map((type) {
                      return Padding(
                        padding: EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(type.label),
                          selected: _selectedReport == type,
                          onSelected: (_) {
                            setState(() {
                              _selectedReport = type;
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                
                SizedBox(height: 20),
                
                // Date Range
                if (_selectedDateRange != null)
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Theme.of(context).dividerColor,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Date Range:',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        Text(
                          '${DateFormat('MMM dd, yyyy').format(_selectedDateRange!.start)} - '
                          '${DateFormat('MMM dd, yyyy').format(_selectedDateRange!.end)}',
                        ),
                      ],
                    ),
                  ),
                
                SizedBox(height: 20),
                
                // Key Metrics
                Text(
                  'Key Metrics',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    AmountCard(
                      title: 'Total Revenue',
                      amount: stats['totalRevenue'] ?? 0,
                      icon: Icons.attach_money,
                      color: Colors.green,
                      showTrend: true,
                      trendPercentage: stats['growth'] ?? 0,
                    ),
                    AmountCard(
                      title: 'Outstanding',
                      amount: stats['outstanding'] ?? 0,
                      icon: Icons.pending,
                      color: Colors.orange,
                    ),
                    AmountCard(
                      title: 'Overdue',
                      amount: stats['overdueAmount'] ?? 0,
                      icon: Icons.warning,
                      color: Colors.red,
                    ),
                    AmountCard(
                      title: 'Avg. Invoice',
                      amount: stats['totalInvoices'] > 0
                          ? (stats['totalRevenue'] ?? 0) / stats['totalInvoices']
                          : 0,
                      icon: Icons.assessment,
                      color: Colors.blue,
                    ),
                  ],
                ),
                
                SizedBox(height: 30),
                
                // Revenue Chart
                Text(
                  'Revenue Trend',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16),
                Container(
                  height: 300,
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SfCartesianChart(
                    primaryXAxis: CategoryAxis(),
                   series: <CartesianSeries<Map<String, dynamic>, String>>[
  LineSeries<Map<String, dynamic>, String>(
    dataSource: monthlyData,
    xValueMapper: (data, _) => data['month'] as String,
    yValueMapper: (data, _) => data['revenue'] as double,
    name: 'Revenue',
    color: Theme.of(context).primaryColor,
    width: 3,
    markerSettings: MarkerSettings(isVisible: true),
  ),
],

                  ),
                ),
                
                SizedBox(height: 30),
                
                // Invoice Status Distribution
                Text(
                  'Invoice Status',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16),
                Container(
                  height: 300,
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SfCircularChart(
                    series: <CircularSeries>[
                      DoughnutSeries<Map<String, dynamic>, String>(
                        dataSource: [
                          {
                            'status': 'Paid',
                            'count': stats['paidInvoices'] ?? 0,
                            'color': Colors.green,
                          },
                          {
                            'status': 'Unpaid',
                            'count': stats['unpaidInvoices'] ?? 0,
                            'color': Colors.orange,
                          },
                          {
                            'status': 'Overdue',
                            'count': stats['overdueInvoices'] ?? 0,
                            'color': Colors.red,
                          },
                          {
                            'status': 'Draft',
                            'count': stats['draftInvoices'] ?? 0,
                            'color': Colors.grey,
                          },
                        ],
                        xValueMapper: (data, _) => data['status'] as String,
                        yValueMapper: (data, _) => data['count'] as int,
                        pointColorMapper: (data, _) => data['color'] as Color,
                        dataLabelSettings: DataLabelSettings(isVisible: true),
                      ),
                    ],
                  ),
                ),
                
                SizedBox(height: 30),
                
                // Recent Activity
                Text(
                  'Recent Activity',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16),
                ...provider.getRecentInvoices(5).map((invoice) {
                  return Card(
                    margin: EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: invoice.statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.receipt,
                          color: invoice.statusColor,
                        ),
                      ),
                      title: Text(invoice.invoiceNumber),
                      subtitle: Text(
                        '${invoice.client.name} • ${DateFormat('MMM dd').format(invoice.issueDate)}',
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '\$${invoice.total.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 4),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: invoice.statusColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              invoice.formattedStatus,
                              style: TextStyle(
                                fontSize: 10,
                                color: invoice.statusColor,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _showFilterDialog() async {
    final DateTimeRange? result = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _selectedDateRange ??
          DateTimeRange(
            start: DateTime.now().subtract(Duration(days: 30)),
            end: DateTime.now(),
          ),
    );

    if (result != null) {
      setState(() {
        _selectedDateRange = result;
      });
    }
  }

  void _exportReport() {
    // Implement report export functionality
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Export Report'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.picture_as_pdf),
              title: Text('Export as PDF'),
              onTap: () {
                Navigator.pop(context);
                // Export as PDF
              },
            ),
            ListTile(
              leading: Icon(Icons.table_chart),
              title: Text('Export as Excel'),
              onTap: () {
                Navigator.pop(context);
                // Export as Excel
              },
            ),
            ListTile(
              leading: Icon(Icons.image),
              title: Text('Export as Image'),
              onTap: () {
                Navigator.pop(context);
                // Export as Image
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Report Type Enum
enum ReportType {
  revenue('Revenue'),
  invoices('Invoices'),
  clients('Clients'),
  payments('Payments'),
  trends('Trends');
  
  final String label;
  const ReportType(this.label);
}