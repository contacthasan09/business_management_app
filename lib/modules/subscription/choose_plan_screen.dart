// lib/modules/subscription/choose_plan_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/subscription_provider.dart';
import '../../core/models/subscription.dart';

class ChoosePlanScreen extends StatefulWidget {
  @override
  _ChoosePlanScreenState createState() => _ChoosePlanScreenState();
}

class _ChoosePlanScreenState extends State<ChoosePlanScreen> {
  String _selectedCurrency = 'USD';
  BillingCycle _selectedBillingCycle = BillingCycle.monthly;
  
  @override
  Widget build(BuildContext context) {
    final subscriptionProvider = Provider.of<SubscriptionProvider>(context);
    final packages = subscriptionProvider.getAvailablePackages();
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Choose Your Plan'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Currency Selector
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select Currency',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        _buildCurrencyButton('USD', '\$'),
                        SizedBox(width: 10),
                        _buildCurrencyButton('BDT', '৳'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 20),
            
            // Billing Cycle Selector
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Billing Cycle',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        _buildBillingCycleButton('Monthly', BillingCycle.monthly),
                        SizedBox(width: 10),
                        _buildBillingCycleButton('Every 6 Months', BillingCycle.every_6_months),
                        SizedBox(width: 10),
                        _buildBillingCycleButton('Yearly', BillingCycle.yearly),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 20),
            
            // Plans List
            Expanded(
              child: ListView.builder(
                itemCount: packages.length,
                itemBuilder: (context, index) {
                  final package = packages[index];
                  return _buildPlanCard(package, subscriptionProvider);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildCurrencyButton(String currency, String symbol) {
    return Expanded(
      child: OutlinedButton(
        onPressed: () {
          setState(() {
            _selectedCurrency = currency;
          });
        },
        style: OutlinedButton.styleFrom(
          backgroundColor: _selectedCurrency == currency 
              ? Theme.of(context).primaryColor.withOpacity(0.1)
              : null,
          side: BorderSide(
            color: _selectedCurrency == currency
                ? Theme.of(context).primaryColor
                : Colors.grey,
          ),
        ),
        child: Text('$symbol $currency'),
      ),
    );
  }
  
  Widget _buildBillingCycleButton(String label, BillingCycle cycle) {
    return Expanded(
      child: OutlinedButton(
        onPressed: () {
          setState(() {
            _selectedBillingCycle = cycle;
          });
        },
        style: OutlinedButton.styleFrom(
          backgroundColor: _selectedBillingCycle == cycle 
              ? Theme.of(context).primaryColor.withOpacity(0.1)
              : null,
          side: BorderSide(
            color: _selectedBillingCycle == cycle
                ? Theme.of(context).primaryColor
                : Colors.grey,
          ),
        ),
        child: Text(label),
      ),
    );
  }
  
  Widget _buildPlanCard(SubscriptionPackage package, SubscriptionProvider provider) {
    final monthlyPrice = package.getMonthlyEquivalent(_selectedCurrency, _selectedBillingCycle);
    final totalPrice = package.getFormattedTotalPrice(_selectedCurrency, _selectedBillingCycle);
    final pricePerMonth = package.getFormattedPrice(_selectedCurrency, _selectedBillingCycle);
    
    return Card(
      margin: EdgeInsets.only(bottom: 16),
      color: package.isPopular ? Theme.of(context).primaryColor.withOpacity(0.1) : null,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: package.color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    package.name,
                    style: TextStyle(
                      color: package.color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (package.isPopular) ...[
                  SizedBox(width: 10),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'POPULAR',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            
            SizedBox(height: 10),
            
            Text(
              package.description,
              style: TextStyle(
                color: Colors.grey[600],
              ),
            ),
            
            SizedBox(height: 20),
            
            // Price
            Row(
              children: [
                Text(
                  totalPrice,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      '$pricePerMonth/${_selectedBillingCycle == BillingCycle.yearly ? 'year' : 'month'}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            
            if (_selectedBillingCycle != BillingCycle.monthly) ...[
              SizedBox(height: 5),
              Text(
                'Equivalent to ${provider.formatCurrency(monthlyPrice, _selectedCurrency)}/month',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.green,
                ),
              ),
            ],
            
            SizedBox(height: 20),
            
            // Features
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: package.features.map((feature) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          feature,
                          style: TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
            
            SizedBox(height: 20),
            
            // Subscribe Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  _showPaymentDialog(package, provider);
                },
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: package.color,
                ),
                child: provider.isLoading
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text(
                        'Get ${package.name}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  void _showPaymentDialog(SubscriptionPackage package, SubscriptionProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirm Subscription'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('You are about to subscribe to:'),
            SizedBox(height: 10),
            Text(
              '${package.name} - ${_selectedBillingCycle == BillingCycle.monthly ? 'Monthly' : _selectedBillingCycle == BillingCycle.every_6_months ? 'Every 6 Months' : 'Yearly'}',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text('Price: ${package.getFormattedTotalPrice(_selectedCurrency, _selectedBillingCycle)}'),
            SizedBox(height: 20),
            Text('Select Payment Method:'),
            SizedBox(height: 10),
            // Add payment method options here (Stripe, PayPal, etc.)
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _processSubscription(package, provider);
            },
            child: Text('Subscribe'),
          ),
        ],
      ),
    );
  }
  
  Future<void> _processSubscription(SubscriptionPackage package, SubscriptionProvider provider) async {
    try {
      await provider.subscribe(
        plan: package.plan,
        billingCycle: _selectedBillingCycle,
        currency: _selectedCurrency,
        paymentMethodId: 'test_payment_id', // Replace with actual payment method
        paymentProvider: 'stripe', // or 'paypal'
      );
      
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Successfully subscribed to ${package.name}!'),
          backgroundColor: Colors.green,
        ),
      );
      
      // Navigate back or to dashboard
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to subscribe: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}