// lib/modules/dashboard/dashboard_screen.dart
import 'package:badges/badges.dart' as badges;
import 'package:flutter/material.dart';
import 'package:invoice_pro_plus/core/widgets/invoice/amount_card.dart';
import 'package:invoice_pro_plus/modules/clients/clients_screen.dart';
import 'package:invoice_pro_plus/modules/qr/qr_scanner_screen.dart';
import 'package:invoice_pro_plus/modules/subscription/choose_plan_screen.dart';
import 'package:invoice_pro_plus/providers/subscription_provider.dart';
import 'package:invoice_pro_plus/providers/user_provider.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:shimmer/shimmer.dart';

import '../../../core/models/invoice.dart';
import '../../../providers/invoice_provider.dart';
import '../../../core/widgets/common/custom_appbar.dart';
import '../../../core/widgets/invoice/invoice_card.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedFilter = 'all';
  bool _showSearch = false;
  String _searchQuery = '';
  int _selectedTimeRange = 0; // 0: Monthly, 1: Quarterly, 2: Yearly
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }
  
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: SafeArea(
        child: Consumer<InvoiceProvider>(
          builder: (context, provider, child) {
            final stats = provider.getDashboardStats();
            final filteredInvoices = _filterInvoices(provider.invoices);
            
            return NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  // Custom App Bar with Search
                  SliverAppBar(
                    floating: true,
                    pinned: true,
                    elevation: 0,
                    backgroundColor: Theme.of(context).colorScheme.surface,
                    title: _showSearch
                        ? _buildSearchField()
                        : Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                                child: Icon(
                                  Icons.receipt_long,
                                  color: Theme.of(context).primaryColor,
                                  size: 20,
                                ),
                              ),
                              SizedBox(width: 12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Dashboard',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).colorScheme.onSurface,
                                    ),
                                  ),
                                  Consumer<UserProvider>(
                                    builder: (context, userProvider, child) {
                                      if (userProvider.user != null) {
                                        return Text(
                                          'Welcome, ${userProvider.userData['name']?.split(' ').first ?? 'User'}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                          ),
                                        );
                                      }
                                      return SizedBox.shrink();
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                    actions: _showSearch
                        ? [
                            IconButton(
                              icon: Icon(Icons.close),
                              onPressed: () {
                                setState(() {
                                  _showSearch = false;
                                  _searchQuery = '';
                                });
                              },
                            ),
                          ]
                        : [
                            badges.Badge(
                              position: badges.BadgePosition.topEnd(top: -8, end: -8),
                              badgeContent: Text(
                                '3',
                                style: TextStyle(color: Colors.white, fontSize: 10),
                              ),
                              showBadge: true,
                              child: IconButton(
                                icon: Icon(Icons.notifications),
                                onPressed: () {},
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.search),
                              onPressed: () {
                                setState(() {
                                  _showSearch = true;
                                });
                              },
                            ),
                            PopupMenuButton<String>(
                              icon: Icon(Icons.more),
                              onSelected: (value) {
                                _handleMenuSelection(value, context);
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: 'settings',
                                  child: Row(
                                    children: [
                                      Icon(Icons.settings, size: 18),
                                      SizedBox(width: 8),
                                      Text('Settings'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'backup',
                                  child: Row(
                                    children: [
                                      Icon(Icons.cloud_upload, size: 18),
                                      SizedBox(width: 8),
                                      Text('Backup Data'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'help',
                                  child: Row(
                                    children: [
                                      Icon(Icons.info, size: 18),
                                      SizedBox(width: 8),
                                      Text('Help & Support'),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                    bottom: PreferredSize(
                      preferredSize: Size.fromHeight(60),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          border: Border(
                            bottom: BorderSide(
                              color: Theme.of(context).dividerColor,
                              width: 0.5,
                            ),
                          ),
                        ),
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              child: TabBar(
                                controller: _tabController,
                                labelColor: Theme.of(context).primaryColor,
                                unselectedLabelColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                indicatorSize: TabBarIndicatorSize.tab,
                                indicatorWeight: 3,
                                indicatorPadding: EdgeInsets.symmetric(horizontal: 8),
                                labelStyle: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                                tabs: [
                                  Tab(
                                    icon: Icon(Icons.home, size: 20),
                                    text: 'Overview',
                                  ),
                                  Tab(
                                    icon: Icon(Icons.receipt, size: 20),
                                    text: 'Invoices',
                                  ),
                                  Tab(
                                    icon: Icon(Icons.bar_chart, size: 20),
                                    text: 'Analytics',
                                  ),
                                  Tab(
                                    icon: Icon(Icons.people, size: 20),
                                    text: 'Clients',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ];
              },
              body: TabBarView(
                controller: _tabController,
                children: [
                  _buildOverviewTab(context, provider, stats, filteredInvoices),
                  _buildInvoicesTab(provider),
                  _buildAnalyticsTab(provider),
                  _buildClientsTab(),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).primaryColor.withOpacity(0.3),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: _createInvoice,
          icon: Icon(Icons.add),
          label: Text('New Invoice'),
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
  
  Widget _buildSearchField() {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: TextField(
        autofocus: true,
        decoration: InputDecoration(
          hintText: 'Search invoices, clients...',
          border: InputBorder.none,
          prefixIcon: Icon(Icons.search, size: 18),
          contentPadding: EdgeInsets.symmetric(vertical: 0),
        ),
        style: TextStyle(fontSize: 14),
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
      ),
    );
  }
  
  Widget _buildOverviewTab(BuildContext context, InvoiceProvider provider, 
      Map<String, dynamic> stats, List<Invoice> filteredInvoices) {
    return RefreshIndicator(
      onRefresh: () => provider.loadInvoices(),
      child: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            // Subscription Status
            _buildSubscriptionStatus(context),
            
            // Stats Cards with Neumorphic Design
            _buildStatsSection(stats),
            
            // Quick Actions Grid
            _buildQuickActions(),
            
            // Charts Section
            _buildChartsSection(provider),
            
            // Recent Invoices Header
            Container(
              margin: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Invoices',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Theme.of(context).dividerColor,
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedFilter,
                        items: [
                          DropdownMenuItem(
                            value: 'all',
                            child: Row(
                              children: [
                                Icon(Icons.receipt, size: 16),
                                SizedBox(width: 6),
                                Text('All'),
                              ],
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'paid',
                            child: Row(
                              children: [
                                Icon(Icons.check_circle, size: 16, color: Colors.green),
                                SizedBox(width: 6),
                                Text('Paid'),
                              ],
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'unpaid',
                            child: Row(
                              children: [
                                Icon(Icons.access_time, size: 16, color: Colors.orange),
                                SizedBox(width: 6),
                                Text('Unpaid'),
                              ],
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'overdue',
                            child: Row(
                              children: [
                                Icon(Icons.warning, size: 16, color: Colors.red),
                                SizedBox(width: 6),
                                Text('Overdue'),
                              ],
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedFilter = value!;
                          });
                        },
                        icon: Icon(Icons.arrow_downward, size: 16),
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Invoices List
            if (filteredInvoices.isEmpty)
              _buildEmptyState()
            else
              Column(
                children: filteredInvoices.take(5).map((invoice) {
                  return Container(
                    margin: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: InvoiceCard(
                      invoice: invoice,
                      onTap: () => _viewInvoice(invoice),
                    ),
                  );
                }).toList(),
              ),
              
            SizedBox(height: 100), // Space for FAB
          ],
        ),
      ),
    );
  }
  
  Widget _buildSubscriptionStatus(BuildContext context) {
    final subscriptionProvider = Provider.of<SubscriptionProvider>(context);
    final subscription = subscriptionProvider.currentSubscription;
    
    if (subscription == null) {
      return _buildUpgradePrompt(context);
    }
    
    return Container(
      margin: EdgeInsets.all(20),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 0,
        color: subscription.isActive 
            ? subscription.isTrial 
                ? Colors.blue.withOpacity(0.05)
                : Theme.of(context).primaryColor.withOpacity(0.05)
            : Colors.orange.withOpacity(0.05),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: subscription.isTrial 
                              ? Colors.blue.withOpacity(0.1) 
                              : Theme.of(context).primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          subscription.isTrial ? Icons.star : Icons.workspace_premium,
                          color: subscription.isTrial ? Colors.blue : Theme.of(context).primaryColor,
                          size: 24,
                        ),
                      ),
                      SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${subscription.formattedPlanName} Plan',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            subscription.formattedBillingCycle,
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: subscription.isActive 
                          ? Colors.green.withOpacity(0.1) 
                          : Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          subscription.isActive ? Icons.check_circle : Icons.error,
                          size: 12,
                          color: subscription.isActive ? Colors.green : Colors.orange,
                        ),
                        SizedBox(width: 4),
                        Text(
                          subscription.formattedStatus.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: subscription.isActive ? Colors.green : Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 16),
              
              if (subscription.isTrial) ...[
                Column(
                  children: [
                    LinearProgressIndicator(
                      value: (30 - subscription.daysLeftInTrial) / 30,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                      borderRadius: BorderRadius.circular(10),
                      minHeight: 8,
                    ),
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${subscription.daysLeftInTrial} days left in trial',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue,
                          ),
                        ),
                        Text(
                          '${(30 - subscription.daysLeftInTrial)}/${30} days',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
              
              if (!subscription.isTrial && subscription.currentPeriodEnd != null) ...[
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                    SizedBox(width: 6),
                    Text(
                      'Renews on ${DateFormat('MMM dd, yyyy').format(subscription.currentPeriodEnd!)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
              
              SizedBox(height: 16),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ChoosePlanScreen()),
                    );
                  },
                  icon: Icon(
                    subscription.isTrial ? Icons.arrow_upward : Icons.settings,
                    size: 18,
                  ),
                  label: Text(
                    subscription.isTrial ? 'Upgrade Now' : 'Manage Subscription',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: subscription.isTrial 
                        ? Colors.blue 
                        : Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildUpgradePrompt(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(20),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 0,
        color: Colors.orange.withOpacity(0.05),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.star,
                      color: Colors.orange,
                      size: 24,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Unlock Premium Features',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Upgrade to get more features',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              
              SizedBox(height: 16),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ChoosePlanScreen()),
                    );
                  },
                  icon: Icon(Icons.workspace_premium, size: 18),
                  label: Text(
                    'View Plans',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildStatsSection(Map<String, dynamic> stats) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          // Main Revenue Card
          Container(
            margin: EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Theme.of(context).primaryColor.withOpacity(0.9),
                  Theme.of(context).primaryColor.withOpacity(0.7),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).primaryColor.withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.attach_money,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Revenue',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                          Text(
                            '\$${stats['totalRevenue']?.toStringAsFixed(2) ?? '0.00'}',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      Spacer(),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              (stats['growth'] ?? 0) >= 0 
                                  ? Icons.arrow_upward 
                                  : Icons.arrow_downward,
                              size: 12,
                              color: Colors.white,
                            ),
                            SizedBox(width: 4),
                            Text(
                              '${(stats['growth'] ?? 0).toStringAsFixed(1)}%',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Compared to last month',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Stats Grid
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Outstanding',
                  amount: stats['outstanding'] ?? 0,
                  icon: Icons.access_time,
                  color: Colors.orange,
                  trend: 5.2,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  title: 'Overdue',
                  amount: stats['overdueAmount'] ?? 0,
                  icon: Icons.warning,
                  color: Colors.red,
                  trend: -2.1,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Paid Invoices',
                  amount: (stats['paidInvoices'] ?? 0).toDouble(),
                  icon: Icons.check_circle,
                  color: Colors.green,
                  trend: 12.5,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  title: 'Total Invoices',
                  amount: (stats['totalInvoices'] ?? 0).toDouble(),
                  icon: Icons.receipt,
                  color: Colors.purple,
                  trend: 8.3,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatCard({
    required String title,
    required double amount,
    required IconData icon,
    required Color color,
    required double trend,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor,
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: color,
                ),
              ),
              Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: trend >= 0 
                      ? Colors.green.withOpacity(0.1)
                      : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      trend >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                      size: 10,
                      color: trend >= 0 ? Colors.green : Colors.red,
                    ),
                    SizedBox(width: 2),
                    Text(
                      '${trend.abs().toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: trend >= 0 ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            '\$${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildQuickActions() {
    final actions = [
      {
        'icon': Icons.qr_code_scanner,
        'label': 'Scan QR',
        'color': Colors.purple,
        'onTap': () => _openQRScanner(context),
      },
      {
        'icon': Icons.cloud_upload,
        'label': 'Backup',
        'color': Colors.blue,
        'onTap': () {},
      },
      {
        'icon': Icons.bar_chart,
        'label': 'Reports',
        'color': Colors.green,
        'onTap': () {},
      },
      {
        'icon': Icons.settings,
        'label': 'Settings',
        'color': Colors.grey,
        'onTap': () {
          Navigator.pushNamed(context, '/settings');
        },
      },
      {
        'icon': Icons.people,
        'label': 'Clients',
        'color': Colors.orange,
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => ClientsScreen()),
          );
        },
      },
      {
        'icon': Icons.smart_toy, 
        'label': 'AI Assistant',
        'color': Colors.teal,
        'onTap': () {},
      },
      {
        'icon': Icons.cloud_download,
        'label': 'Import',
        'color': Colors.indigo,
        'onTap': () {},
      },
      {
        'icon': Icons.share,
        'label': 'Export',
        'color': Colors.pink,
        'onTap': () {},
      },
    ];
    
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () {},
                child: Row(
                  children: [
                    Text(
                      'View All',
                      style: TextStyle(fontSize: 12),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_right, size: 14) 
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.9,
            ),
            itemCount: actions.length,
            itemBuilder: (context, index) {
              final action = actions[index];
              return GestureDetector(
                onTap: action['onTap'] as VoidCallback,
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Theme.of(context).dividerColor,
                      width: 0.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: (action['color'] as Color).withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          action['icon'] as IconData,
                          color: action['color'] as Color,
                          size: 22,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        action['label'] as String,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
  
  Widget _buildChartsSection(InvoiceProvider provider) {
    final monthlyData = _getMonthlyRevenueData(provider);
    
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).dividerColor,
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Revenue Trend',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.background,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: ['Monthly', 'Quarterly', 'Yearly'].asMap().entries.map((entry) {
                    final index = entry.key;
                    final label = entry.value;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedTimeRange = index;
                        });
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _selectedTimeRange == index
                              ? Theme.of(context).primaryColor
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: _selectedTimeRange == index
                                ? Colors.white
                                : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Container(
            height: 200,
            child: SfCartesianChart(
              primaryXAxis: CategoryAxis(
                majorGridLines: MajorGridLines(width: 0),
                axisLine: AxisLine(width: 0),
                labelStyle: TextStyle(
                  fontSize: 10,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
              primaryYAxis: NumericAxis(
                numberFormat: NumberFormat.compactCurrency(
                  symbol: '\$',
                  decimalDigits: 0,
                ),
                majorGridLines: MajorGridLines(
                  color: Theme.of(context).dividerColor,
                  width: 0.5,
                ),
                axisLine: AxisLine(width: 0),
                labelStyle: TextStyle(
                  fontSize: 10,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
              plotAreaBorderWidth: 0,
              series: <CartesianSeries>[
                LineSeries<Map<String, dynamic>, String>(
                  dataSource: monthlyData,
                  xValueMapper: (data, _) => data['month'] as String,
                  yValueMapper: (data, _) => data['revenue'] as double,
                  color: Theme.of(context).primaryColor,
                  width: 3,
                  markerSettings: MarkerSettings(
                    isVisible: true,
                    shape: DataMarkerType.circle,
                    borderWidth: 2,
                    borderColor: Theme.of(context).primaryColor,
                    color: Colors.white,
                  ),
                  dataLabelSettings: DataLabelSettings(isVisible: false),
                ),
              ],
              tooltipBehavior: TooltipBehavior(
                enable: true,
                header: '',
                format: '{point.x} : {point.y}',
                canShowMarker: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildInvoicesTab(InvoiceProvider provider) {
    final invoices = _searchQuery.isEmpty 
        ? provider.invoices
        : provider.searchInvoices(_searchQuery);
    
    return Column(
      children: [
        // Search and Filter Bar
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(
              bottom: BorderSide(
                color: Theme.of(context).dividerColor,
                width: 0.5,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.background,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search, size: 18, color: Colors.grey),
                      SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'Search invoices...',
                            border: InputBorder.none,
                            hintStyle: TextStyle(fontSize: 14),
                          ),
                          style: TextStyle(fontSize: 14),
                          onChanged: (value) {
                            setState(() {
                              _searchQuery = value;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 12),
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.background,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.filter, size: 18),
              ),
            ],
          ),
        ),
        
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => provider.loadInvoices(),
            child: invoices.isEmpty
                ? _buildEmptyState()
                : ListView.separated(
                    padding: EdgeInsets.all(16),
                    itemCount: invoices.length,
                    separatorBuilder: (context, index) => SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final invoice = invoices[index];
                      return Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: InvoiceCard(
                          invoice: invoice,
                          onTap: () => _viewInvoice(invoice),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildAnalyticsTab(InvoiceProvider provider) {
    final stats = provider.getDashboardStats();
    final monthlyData = _getMonthlyRevenueData(provider);
    
    return RefreshIndicator(
      onRefresh: () => provider.loadInvoices(),
      child: SingleChildScrollView(
        child: Column(
          children: [
            // Summary Cards
            Container(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildAnalyticsCard(
                          title: 'Revenue This Month',
                          value: '\$${(stats['thisMonthRevenue'] ?? 0).toStringAsFixed(2)}',
                          icon: Icons.bar_chart,
                          color: Colors.green,
                          subtitle: '${(stats['growth'] ?? 0).toStringAsFixed(1)}% vs last month',
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _buildAnalyticsCard(
                          title: 'Total Invoices',
                          value: '${stats['totalInvoices'] ?? 0}',
                          icon: Icons.receipt,
                          color: Colors.blue,
                          subtitle: '${stats['paidInvoices'] ?? 0} paid',
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildAnalyticsCard(
                          title: 'Outstanding',
                          value: '\$${stats['outstanding']?.toStringAsFixed(2) ?? '0.00'}',
                          icon: Icons.access_time,
                          color: Colors.orange,
                          subtitle: '${stats['unpaidInvoices'] ?? 0} invoices',
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _buildAnalyticsCard(
                          title: 'Overdue',
                          value: '\$${stats['overdueAmount']?.toStringAsFixed(2) ?? '0.00'}',
                          icon: Icons.warning,
                          color: Colors.red,
                          subtitle: '${stats['overdueInvoices'] ?? 0} invoices',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Revenue Chart
            _buildRevenueChart(monthlyData),
            
            // Invoice Status Distribution
            _buildStatusDistribution(provider),
            
            // Monthly Performance
            _buildMonthlyPerformance(provider),
          ],
        ),
      ),
    );
  }
  
  Widget _buildClientsTab() {
    return ClientsScreen();
  }
  
  Widget _buildAnalyticsCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String subtitle,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor,
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              Spacer(),
            ],
          ),
          SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildRevenueChart(List<Map<String, dynamic>> monthlyData) {
    return Container(
      margin: EdgeInsets.all(20),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).dividerColor,
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Monthly Revenue',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          Container(
            height: 250,
            child: SfCartesianChart(
              primaryXAxis: CategoryAxis(
                majorGridLines: MajorGridLines(width: 0),
                axisLine: AxisLine(width: 0),
                labelStyle: TextStyle(
                  fontSize: 10,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
              primaryYAxis: NumericAxis(
                numberFormat: NumberFormat.compactCurrency(
                  symbol: '\$',
                  decimalDigits: 0,
                ),
                majorGridLines: MajorGridLines(
                  color: Theme.of(context).dividerColor,
                  width: 0.5,
                ),
                axisLine: AxisLine(width: 0),
                labelStyle: TextStyle(
                  fontSize: 10,
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
              plotAreaBorderWidth: 0,
              series: <CartesianSeries>[
                ColumnSeries<Map<String, dynamic>, String>(
                  dataSource: monthlyData,
                  xValueMapper: (data, _) => data['month'] as String,
                  yValueMapper: (data, _) => data['revenue'] as double,
                  color: Theme.of(context).primaryColor.withOpacity(0.8),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(8),
                  ),
                  dataLabelSettings: DataLabelSettings(
                    isVisible: true,
                    labelAlignment: ChartDataLabelAlignment.top,
                    textStyle: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
              tooltipBehavior: TooltipBehavior(
                enable: true,
                header: '',
                format: '{point.x} \n \$ {point.y}',
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatusDistribution(InvoiceProvider provider) {
    final paid = provider.getInvoicesByStatus(InvoiceStatus.paid).length;
    final unpaid = provider.getUnpaidInvoices().length;
    final overdue = provider.getOverdueInvoices().length;
    final draft = provider.getInvoicesByStatus(InvoiceStatus.draft).length;
    
    final total = paid + unpaid + overdue + draft;
    
    return Container(
      margin: EdgeInsets.all(20),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).dividerColor,
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Invoice Status Distribution',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          Container(
            height: 200,
            child: SfCircularChart(
              legend: Legend(
                isVisible: true,
                overflowMode: LegendItemOverflowMode.wrap,
                position: LegendPosition.bottom,
                textStyle: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              series: <CircularSeries>[
                DoughnutSeries<Map<String, dynamic>, String>(
                  dataSource: [
                    {'status': 'Paid', 'count': paid, 'color': Colors.green},
                    {'status': 'Unpaid', 'count': unpaid, 'color': Colors.blue},
                    {'status': 'Overdue', 'count': overdue, 'color': Colors.red},
                    {'status': 'Draft', 'count': draft, 'color': Colors.grey},
                  ],
                  xValueMapper: (data, _) => data['status'],
                  yValueMapper: (data, _) => data['count'],
                  pointColorMapper: (data, _) => data['color'],
                  dataLabelSettings: DataLabelSettings(
                    isVisible: true,
                    labelPosition: ChartDataLabelPosition.outside,
                    textStyle: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  innerRadius: '60%',
                ),
              ],
            ),
          ),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatusIndicator('Paid', paid, total, Colors.green),
              _buildStatusIndicator('Unpaid', unpaid, total, Colors.blue),
              _buildStatusIndicator('Overdue', overdue, total, Colors.red),
              _buildStatusIndicator('Draft', draft, total, Colors.grey),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatusIndicator(String label, int count, int total, Color color) {
    final percentage = total > 0 ? (count / total * 100) : 0;
    
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              count.toString(),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ),
        SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
          ),
        ),
        SizedBox(height: 2),
        Text(
          '${percentage.toStringAsFixed(1)}%',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
  
  Widget _buildMonthlyPerformance(InvoiceProvider provider) {
    final monthlyData = provider.getMonthlyRevenue();
    
    return Container(
      margin: EdgeInsets.all(20),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).dividerColor,
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Monthly Performance',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () {},
                child: Row(
                  children: [
                    Text(
                      'View Details',
                      style: TextStyle(fontSize: 12),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_right, size: 14),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Column(
            children: monthlyData.take(6).map((data) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        data['month'] as String,
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: LinearProgressIndicator(
                        value: (data['revenue'] as double) / 5000,
                        backgroundColor: Theme.of(context).dividerColor,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).primaryColor,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        minHeight: 8,
                      ),
                    ),
                    SizedBox(width: 12),
                    Text(
                      '\$${(data['revenue'] as double).toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
  
  Widget _buildEmptyState() {
    return Container(
      height: 300,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.receipt,
                size: 48,
                color: Theme.of(context).primaryColor,
              ),
            ),
            SizedBox(height: 20),
            Text(
              'No invoices found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Create your first invoice to get started',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _createInvoice,
              icon: Icon(Icons.add),
              label: Text('Create Invoice'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  List<Invoice> _filterInvoices(List<Invoice> invoices) {
    if (_searchQuery.isNotEmpty) {
      return invoices.where((invoice) {
        return invoice.invoiceNumber.toLowerCase().contains(_searchQuery.toLowerCase()) ||
               invoice.client.name.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }
    
    switch (_selectedFilter) {
      case 'paid':
        return invoices.where((i) => i.isPaid).toList();
      case 'unpaid':
        return invoices.where((i) => !i.isPaid && !i.isOverdue).toList();
      case 'overdue':
        return invoices.where((i) => i.isOverdue).toList();
      default:
        return invoices;
    }
  }
  
  List<Map<String, dynamic>> _getMonthlyRevenueData(InvoiceProvider provider) {
    try {
      final monthlyData = provider.getMonthlyRevenue();
      if (monthlyData.isNotEmpty) {
        return monthlyData;
      }
    } catch (e) {
      print('Error getting monthly data: $e');
    }
    
    // Fallback dummy data
    final now = DateTime.now();
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
    final revenues = [1200.0, 1500.0, 1000.0, 1800.0, 2000.0, 1700.0];
    
    return List.generate(6, (index) {
      return {
        'month': months[index],
        'revenue': revenues[index],
      };
    });
  }
  
  void _handleMenuSelection(String value, BuildContext context) {
    switch (value) {
      case 'settings':
        Navigator.pushNamed(context, '/settings');
        break;
      case 'backup':
        // Implement backup functionality
        break;
      case 'help':
        // Implement help functionality
        break;
    }
  }
  
  void _openQRScanner(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => QRScannerScreen()),
    );
  }
  
  void _createInvoice() {
    Navigator.pushNamed(context, '/create-invoice');
  }
  
  void _viewInvoice(Invoice invoice) {
    Navigator.pushNamed(
      context,
      '/invoice-detail',
      arguments: invoice,
    );
  }
}