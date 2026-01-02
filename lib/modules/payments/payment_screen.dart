// lib/modules/payments/payment_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:invoice_pro_plus/providers/invoice_provider.dart';
import 'package:provider/provider.dart';
import '../../../core/models/invoice.dart' hide PaymentMethod;
import '../../../core/models/payment.dart';
import '../../../providers/payment_provider.dart';
import '../../../core/services/payment_service.dart';
import '../../../core/widgets/common/custom_appbar.dart';

class PaymentScreen extends StatefulWidget {
  final Invoice invoice;
  
  PaymentScreen({required this.invoice});
  
  @override
  _PaymentScreenState createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  PaymentMethod _selectedMethod = PaymentMethod.cash;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  bool _isProcessing = false;
  bool _showCardForm = false;
  
  @override
  void initState() {
    super.initState();
    _amountController.text = widget.invoice.balanceDue.toStringAsFixed(2);
  }
  
  @override
  Widget build(BuildContext context) {
    final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
    final balanceDue = widget.invoice.balanceDue;
    
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Record Payment',
        actions: [
          IconButton(
            icon: Icon(Icons.history),
            onPressed: () => _viewPaymentHistory(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Invoice Info Card
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Invoice ${widget.invoice.invoiceNumber}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text('Client: ${widget.invoice.client.name}'),
                    Text('Due Date: ${_formatDate(widget.invoice.dueDate)}'),
                    SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Balance Due',
                          style: TextStyle(fontSize: 16),
                        ),
                        Text(
                          '\$${balanceDue.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 24),
            
            // Payment Method Selection
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Payment Method',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    
                    // Payment Method Cards
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: PaymentMethod.values.map((method) {
                        return _buildMethodCard(method);
                      }).toList(),
                    ),
                    
                    // Stripe Card Form
                    if (_selectedMethod == PaymentMethod.stripe && _showCardForm)
                      _buildCardForm(),
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 24),
            
            // Amount & Notes
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Payment Details',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    
                    TextFormField(
                      controller: _amountController,
                      decoration: InputDecoration(
                        labelText: 'Amount',
                        prefixText: '\$',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Required';
                        final amount = double.tryParse(value);
                        if (amount == null) return 'Invalid amount';
                        if (amount > balanceDue) return 'Amount exceeds balance';
                        return null;
                      },
                    ),
                    
                    SizedBox(height: 16),
                    
                    TextFormField(
                      controller: _notesController,
                      decoration: InputDecoration(
                        labelText: 'Notes (Optional)',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 32),
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Cancel'),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isProcessing ? null : _processPayment,
                    child: _isProcessing 
                        ? CircularProgressIndicator(color: Colors.white)
                        : Text('Record Payment'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor,
                      padding: EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
            
            // Quick Payment Options
            SizedBox(height: 24),
            Text(
              'Quick Payments',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _setAmount(balanceDue * 0.5),
                    child: Text('50%'),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _setAmount(balanceDue),
                    child: Text('Full'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildMethodCard(PaymentMethod method) {
    final isSelected = _selectedMethod == method;
    final methodInfo = _getMethodInfo(method);
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedMethod = method;
          _showCardForm = method == PaymentMethod.stripe;
        });
      },
      child: Container(
        width: 100,
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected 
              ? methodInfo.color.withOpacity(0.1)
              : Colors.grey.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? methodInfo.color : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(methodInfo.icon, color: methodInfo.color),
            SizedBox(height: 8),
            Text(
              methodInfo.name,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: methodInfo.color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildCardForm() {
    return Container(
      margin: EdgeInsets.only(top: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          // Card number field
          TextFormField(
            decoration: InputDecoration(
              labelText: 'Card Number',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.credit_card),
            ),
            keyboardType: TextInputType.number,
          ),
          
          SizedBox(height: 12),
          
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Expiry',
                    border: OutlineInputBorder(),
                    hintText: 'MM/YY',
                  ),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  decoration: InputDecoration(
                    labelText: 'CVC',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          
          SizedBox(height: 12),
          
          TextFormField(
            decoration: InputDecoration(
              labelText: 'Cardholder Name',
              border: OutlineInputBorder(),
            ),
          ),
          
          SizedBox(height: 16),
          
          // Stripe is secure badge
          Row(
            children: [
              Icon(Icons.lock, color: Colors.green, size: 16),
              SizedBox(width: 8),
              Text(
                'Payments secured by Stripe',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  MethodInfo _getMethodInfo(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.cash:
        return MethodInfo('Cash', Icons.money, Colors.green);
      case PaymentMethod.cashOnDelivery:
        return MethodInfo('COD', Icons.local_shipping, Colors.orange);
      case PaymentMethod.creditCard:
        return MethodInfo('Card', Icons.credit_card, Colors.blue);
      case PaymentMethod.bankTransfer:
        return MethodInfo('Bank', Icons.account_balance, Colors.purple);
      case PaymentMethod.stripe:
        return MethodInfo('Stripe', Icons.payment, Colors.deepPurple);
      case PaymentMethod.paypal:
        return MethodInfo('PayPal', Icons.paypal, Colors.blue[800]!);
      case PaymentMethod.other:
        return MethodInfo('Other', Icons.more_horiz, Colors.grey);
    }
  }
  
  void _setAmount(double amount) {
    setState(() {
      _amountController.text = amount.toStringAsFixed(2);
    });
  }
  
  Future<void> _processPayment() async {
    if (_amountController.text.isEmpty) return;
    
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) return;
    
    setState(() {
      _isProcessing = true;
    });
    
    try {
      Payment? payment;
      
      switch (_selectedMethod) {
        case PaymentMethod.stripe:
          payment = await _processStripePayment(amount);
          break;
          
        default:
          payment = Payment(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            invoiceId: widget.invoice.id,
            amount: amount,
            method: _selectedMethod,
            notes: _notesController.text,
            paymentDate: DateTime.now(),
            createdAt: DateTime.now(),
          );
          break;
      }
      
      if (payment != null) {
        final paymentProvider = Provider.of<PaymentProvider>(context, listen: false);
        await paymentProvider.recordPayment(payment);
        
        // Update invoice status if fully paid
        if (widget.invoice.balanceDue - amount <= 0) {
          await Provider.of<InvoiceProvider>(context, listen: false)
              .markAsPaid(widget.invoice.id);
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment recorded successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }
  
  Future<Payment?> _processStripePayment(double amount) async {
    try {
      // Initialize Stripe
      
    //  final stripe = Stripe.instance;
      
      // Create payment intent
      final clientSecret = await PaymentService.createStripePaymentIntent(
        amount: (amount * 100).toInt(), // Convert to cents
        currency: 'usd',
      );
      
      // Confirm payment (this would show Stripe's payment sheet)
      // For now, simulate success
      await Future.delayed(Duration(seconds: 2));
      
      return Payment(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        invoiceId: widget.invoice.id,
        amount: amount,
        method: PaymentMethod.stripe,
        notes: _notesController.text,
        paymentDate: DateTime.now(),
        createdAt: DateTime.now(),
        stripePaymentId: 'pi_${DateTime.now().millisecondsSinceEpoch}',
      );
    } catch (e) {
      rethrow;
    }
  }
  
  void _viewPaymentHistory() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        final payments = widget.invoice.payments;
        
        return Container(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Payment History',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 16),
              
              if (payments.isEmpty)
                Center(
                  child: Text('No payments recorded'),
                )
              else
                ...payments.map((payment) {
                  return ListTile(
                    leading: Icon(_getMethodInfo(payment.method).icon,
                        color: _getMethodInfo(payment.method).color),
                    title: Text('\$${payment.amount.toStringAsFixed(2)}'),
                    subtitle: Text(_formatDate(payment.paymentDate)),
                    trailing: Text(payment.formattedMethod),
                  );
                }).toList(),
            ],
          ),
        );
      },
    );
  }
  
  String _formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }
}

class MethodInfo {
  final String name;
  final IconData icon;
  final Color color;
  
  MethodInfo(this.name, this.icon, this.color);
}