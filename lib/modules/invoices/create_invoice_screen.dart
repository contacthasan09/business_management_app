// lib/modules/invoices/create_invoice_screen.dart
import 'package:flutter/material.dart';
import 'package:invoice_pro_plus/providers/client_provider.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/models/invoice.dart' hide PaymentMethod;
import '../../../core/models/client.dart';
import '../../../core/models/payment.dart';
import '../../../providers/invoice_provider.dart';
import '../../../providers/ai_provider.dart';
import '../../../core/widgets/common/custom_textfield.dart';
import '../../../core/widgets/ai/ai_assistant.dart';
import '../../../core/widgets/invoice/item_tile.dart';

class CreateInvoiceScreen extends StatefulWidget {
  @override
  _CreateInvoiceScreenState createState() => _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends State<CreateInvoiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _itemsKey = GlobalKey<FormState>();
  final _clientFormKey = GlobalKey<FormState>();
  
  // Controllers
  final TextEditingController _issueDateController = TextEditingController();
  final TextEditingController _dueDateController = TextEditingController();
  final TextEditingController _taxController = TextEditingController(text: '0');
  final TextEditingController _discountController = TextEditingController(text: '0');
  final TextEditingController _notesController = TextEditingController();
  
  // Client controllers
  final TextEditingController _clientNameController = TextEditingController();
  final TextEditingController _clientEmailController = TextEditingController();
  final TextEditingController _clientPhoneController = TextEditingController();
  final TextEditingController _clientAddressController = TextEditingController();
  
  // Item form controllers
  final TextEditingController _itemNameController = TextEditingController();
  final TextEditingController _itemDescController = TextEditingController();
  final TextEditingController _itemQtyController = TextEditingController(text: '1');
  final TextEditingController _itemPriceController = TextEditingController();
  final TextEditingController _itemUnitController = TextEditingController();
  
  // State
  Client? _selectedClient;
  final List<InvoiceItem> _items = [];
  DateTime _issueDate = DateTime.now();
  DateTime _dueDate = DateTime.now().add(Duration(days: 30));
  bool _isAIGenerating = false;
  String? _aiGeneratedNotes;
  bool _showManualClientForm = false;
   PaymentMethod _selectedPaymentMethod = PaymentMethod.cash;

  bool _isPaymentMethodExpanded = false;
  
  @override
  void initState() {
    super.initState();
    _issueDateController.text = DateFormat('dd/MM/yyyy').format(_issueDate);
    _dueDateController.text = DateFormat('dd/MM/yyyy').format(_dueDate);
  }

  @override
  void dispose() {
    // Dispose all controllers
    _issueDateController.dispose();
    _dueDateController.dispose();
    _taxController.dispose();
    _discountController.dispose();
    _notesController.dispose();
    
    // Client controllers
    _clientNameController.dispose();
    _clientEmailController.dispose();
    _clientPhoneController.dispose();
    _clientAddressController.dispose();
    
    // Item controllers
    _itemNameController.dispose();
    _itemDescController.dispose();
    _itemQtyController.dispose();
    _itemPriceController.dispose();
    _itemUnitController.dispose();
    
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final invoiceProvider = Provider.of<InvoiceProvider>(context, listen: false);
    final clientProvider = Provider.of<ClientProvider>(context);
    final aiProvider = Provider.of<AIProvider>(context);
    final clients = clientProvider.clients;
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Create Invoice'),
        actions: [
          IconButton(
            icon: Icon(Icons.save),
            onPressed: _saveInvoice,
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Creation Method Selector
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            'Choose Creation Method',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => _switchToManualMode(),
                                  icon: Icon(Icons.edit),
                                  label: Text('Manual'),
                                  style: OutlinedButton.styleFrom(
                                    padding: EdgeInsets.symmetric(vertical: 16),
                                    side: BorderSide(
                                      color: !_isAIGenerating 
                                          ? Theme.of(context).primaryColor 
                                          : Colors.grey,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 16),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => _switchToAIMode(),
                                  icon: Icon(Icons.auto_awesome),
                                  label: Text('AI Generate'),
                                  style: OutlinedButton.styleFrom(
                                    padding: EdgeInsets.symmetric(vertical: 16),
                                    side: BorderSide(
                                      color: _isAIGenerating 
                                          ? Theme.of(context).primaryColor 
                                          : Colors.grey,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 20),
                  
                  // AI Assistant Section
                  if (_isAIGenerating)
                    AIAssistant(
                      onGenerate: _generateWithAI,
                      isLoading: aiProvider.isGenerating,
                      usageRemaining: aiProvider.getDailyRemaining(),
                    ),
                  
                  // Client Selection Section
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Client Information',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () {
                                  setState(() {
                                    _showManualClientForm = !_showManualClientForm;
                                    if (_showManualClientForm) {
                                      // Clear selected client when switching to manual form
                                      _selectedClient = null;
                                    }
                                  });
                                },
                                icon: Icon(
                                  _showManualClientForm ? Icons.list : Icons.person_add,
                                  size: 16,
                                ),
                                label: Text(
                                  _showManualClientForm ? 'Select Client' : 'New Client',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          
                          if (!_showManualClientForm)
                            // Existing Clients Dropdown
                            DropdownButtonFormField<Client>(
                              value: _selectedClient,
                              decoration: InputDecoration(
                                labelText: 'Select Existing Client',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.search),
                                suffixIcon: _selectedClient != null
                                    ? IconButton(
                                        icon: Icon(Icons.clear, size: 16),
                                        onPressed: () {
                                          setState(() {
                                            _selectedClient = null;
                                          });
                                        },
                                      )
                                    : null,
                              ),
                              items: [
                                DropdownMenuItem<Client>(
                                  value: null,
                                  child: Text(
                                    '-- Select a client --',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ),
                                ...clients.map((client) {
                                  return DropdownMenuItem<Client>(
                                    value: client,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(client.name),
                                        if (client.email.isNotEmpty)
                                          Text(
                                            client.email,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ],
                              onChanged: (client) {
                                setState(() {
                                  _selectedClient = client;
                                });
                              },
                              validator: (value) {
                                if (value == null && !_showManualClientForm) {
                                  return 'Please select or add a client';
                                }
                                return null;
                              },
                            )
                          else
                            // Manual Client Form
                            Form(
                              key: _clientFormKey,
                              child: Column(
                                children: [
                                  CustomTextField(
                                    label: 'Client Name *',
                                    controller: _clientNameController,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Client name is required';
                                      }
                                      return null;
                                    },
                                    prefixIcon: Icon(Icons.person),
                                  ),
                                  SizedBox(height: 12),
                                  CustomTextField(
                                    label: 'Email',
                                    controller: _clientEmailController,
                                    keyboardType: TextInputType.emailAddress,
                                    prefixIcon: Icon(Icons.email),
                                  ),
                                  SizedBox(height: 12),
                                  CustomTextField(
                                    label: 'Phone',
                                    controller: _clientPhoneController,
                                    keyboardType: TextInputType.phone,
                                    prefixIcon: Icon(Icons.phone),
                                  ),
                                  SizedBox(height: 12),
                                  CustomTextField(
                                    label: 'Address',
                                    controller: _clientAddressController,
                                    maxLines: 2,
                                    prefixIcon: Icon(Icons.location_on),
                                  ),
                                  SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: () {
                                            setState(() {
                                              _showManualClientForm = false;
                                              _clientNameController.clear();
                                              _clientEmailController.clear();
                                              _clientPhoneController.clear();
                                              _clientAddressController.clear();
                                            });
                                          },
                                          child: Text('Cancel'),
                                        ),
                                      ),
                                      SizedBox(width: 12),
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: _saveManualClient,
                                          child: Text('Save Client'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Theme.of(context).primaryColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 16),
                  
                  // Selected Client Info
                  if (_selectedClient != null)
                    Card(
                      color: Colors.blue.withOpacity(0.05),
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: Colors.blue.withOpacity(0.2),
                              child: Icon(
                                Icons.person,
                                color: Colors.blue,
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _selectedClient!.name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  if (_selectedClient!.email.isNotEmpty)
                                    Text(
                                      _selectedClient!.email,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  if (_selectedClient!.phone.isNotEmpty)
                                    Text(
                                      _selectedClient!.phone,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.clear, size: 18),
                              onPressed: () {
                                setState(() {
                                  _selectedClient = null;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  
                  SizedBox(height: 16),
                  
                  // Dates
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dates',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: CustomTextField(
                                  label: 'Issue Date',
                                  controller: _issueDateController,
                                  readOnly: true,
                                  suffixIcon: Icon(Icons.calendar_today),
                                  onTap: () => _selectDate(true),
                                ),
                              ),
                              SizedBox(width: 16),
                              Expanded(
                                child: CustomTextField(
                                  label: 'Due Date',
                                  controller: _dueDateController,
                                  readOnly: true,
                                  suffixIcon: Icon(Icons.calendar_today),
                                  onTap: () => _selectDate(false),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 16),
                  
                  // Payment Method Section
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Preferred Payment Method',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  _isPaymentMethodExpanded 
                                    ? Icons.expand_less 
                                    : Icons.expand_more,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isPaymentMethodExpanded = !_isPaymentMethodExpanded;
                                  });
                                },
                              ),
                            ],
                          ),
                          
                          if (!_isPaymentMethodExpanded)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Container(
                                padding: EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: _selectedPaymentMethod.methodColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  _selectedPaymentMethod.methodIcon,
                                  color: _selectedPaymentMethod.methodColor,
                                  size: 20,
                                ),
                              ),
                              title: Text(
                                _selectedPaymentMethod.formattedMethod,
                                style: TextStyle(fontWeight: FontWeight.w500),
                              ),
                              trailing: Text(
                                'Tap to change',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              onTap: () {
                                setState(() {
                                  _isPaymentMethodExpanded = true;
                                });
                              },
                            )
                          else
                            Column(
                              children: [
                                GridView.builder(
                                  shrinkWrap: true,
                                  physics: NeverScrollableScrollPhysics(),
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 10,
                                    mainAxisSpacing: 10,
                                    childAspectRatio: 3,
                                  ),
                                  itemCount: PaymentMethod.values.length,
                                  itemBuilder: (context, index) {
                                    final method = PaymentMethod.values[index];
                                    return GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          _selectedPaymentMethod = method;
                                          _isPaymentMethodExpanded = false;
                                        });
                                      },
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: method == _selectedPaymentMethod
                                              ? method.methodColor.withOpacity(0.2)
                                              : Colors.grey.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: method == _selectedPaymentMethod
                                                ? method.methodColor
                                                : Colors.transparent,
                                            width: 2,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Padding(
                                              padding: EdgeInsets.all(8),
                                              child: Icon(
                                                method.methodIcon,
                                                color: method.methodColor,
                                                size: 18,
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                method.formattedMethod,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: method == _selectedPaymentMethod
                                                      ? FontWeight.bold
                                                      : FontWeight.normal,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                SizedBox(height: 12),
                                OutlinedButton(
                                  onPressed: () {
                                    setState(() {
                                      _isPaymentMethodExpanded = false;
                                    });
                                  },
                                  child: Text('Done'),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 16),
                  
                  // Items Section
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Items & Services',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.add_circle, 
                                    color: Theme.of(context).primaryColor),
                                onPressed: _showAddItemDialog,
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          
                          if (_items.isEmpty)
                            Container(
                              padding: EdgeInsets.all(32),
                              child: Column(
                                children: [
                                  Icon(Icons.shopping_cart, 
                                      size: 48, color: Colors.grey),
                                  SizedBox(height: 16),
                                  Text(
                                    'No items added',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Add items to create your invoice',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),
                            )
                          else
                            ..._items.map((item) => ItemTile(
                                  item: item,
                                  onDelete: () => _removeItem(item),
                                  onEdit: () => _editItem(item),
                                )),
                          
                          // AI Item Suggestions
                          if (_isAIGenerating && _items.length < 3)
                            Container(
                              margin: EdgeInsets.only(top: 16),
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.blue.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.lightbulb, color: Colors.blue),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Need help with items? Let AI suggest common items for your business.',
                                      style: TextStyle(color: Colors.blue[800]),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _generateItemSuggestions,
                                    child: Text('Suggest Items'),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 16),
                  
                  // Tax & Discount
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tax & Discount',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: CustomTextField(
                                  label: 'Tax Rate (%)',
                                  controller: _taxController,
                                  keyboardType: TextInputType.number,
                                  suffixText: '%',
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                              SizedBox(width: 16),
                              Expanded(
                                child: CustomTextField(
                                  label: 'Discount (%)',
                                  controller: _discountController,
                                  keyboardType: TextInputType.number,
                                  suffixText: '%',
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 16),
                  
                  // AI Generated Notes
                  if (_aiGeneratedNotes != null)
                    Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'AI Generated Notes',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: Icon(Icons.refresh, size: 20),
                                      onPressed: _regenerateNotes,
                                    ),
                                    IconButton(
                                      icon: Icon(Icons.close, size: 20),
                                      onPressed: () {
                                        setState(() {
                                          _aiGeneratedNotes = null;
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.green.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(_aiGeneratedNotes!),
                            ),
                          ],
                        ),
                      ),
                    ),
                  
                  // Manual Notes
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Notes',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 12),
                          TextFormField(
                            controller: _notesController,
                            maxLines: 3,
                            decoration: InputDecoration(
                              hintText: 'Add any notes or terms here...',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 16),
                  
                  // Summary
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Summary',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 12),
                          _buildSummary(),
                          SizedBox(height: 16),
                          // Payment Method Summary
                          Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: _selectedPaymentMethod.methodColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: _selectedPaymentMethod.methodColor.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Icon(
                                    _selectedPaymentMethod.methodIcon,
                                    color: _selectedPaymentMethod.methodColor,
                                    size: 18,
                                  ),
                                ),
                                SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Preferred Payment Method',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    Text(
                                      _selectedPaymentMethod.formattedMethod,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: _selectedPaymentMethod.methodColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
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
                          onPressed: _saveInvoice,
                          child: Text('Save Invoice'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).primaryColor,
                            padding: EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  SizedBox(height: 40),
                ],
              ),
            ),
          ),
          
          // Loading overlay for AI generation
          if (aiProvider.isGenerating)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }
  
  Widget _buildSummary() {
    final subtotal = _calculateSubtotal();
    final tax = _calculateTax();
    final discount = _calculateDiscount();
    final total = subtotal + tax - discount;
    
    return Column(
      children: [
        _buildSummaryRow('Subtotal', subtotal),
        _buildSummaryRow('Tax', tax),
        if (discount > 0) _buildSummaryRow('Discount', -discount),
        Divider(thickness: 2),
        _buildSummaryRow('Total', total, isTotal: true),
      ],
    );
  }
  
  Widget _buildSummaryRow(String label, double amount, {bool isTotal = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 18 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? Theme.of(context).primaryColor : null,
            ),
          ),
          Text(
            '\$${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: isTotal ? 20 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? Theme.of(context).primaryColor : null,
            ),
          ),
        ],
      ),
    );
  }
  
  double _calculateSubtotal() {
    return _items.fold(0, (sum, item) => sum + item.total);
  }
  
  double _calculateTax() {
    final subtotal = _calculateSubtotal();
    final taxRate = double.tryParse(_taxController.text) ?? 0;
    return subtotal * (taxRate / 100);
  }
  
  double _calculateDiscount() {
    final subtotal = _calculateSubtotal();
    final discount = double.tryParse(_discountController.text) ?? 0;
    return subtotal * (discount / 100);
  }
  
  Future<void> _selectDate(bool isIssueDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isIssueDate ? _issueDate : _dueDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    
    if (picked != null) {
      setState(() {
        if (isIssueDate) {
          _issueDate = picked;
          _issueDateController.text = DateFormat('dd/MM/yyyy').format(picked);
        } else {
          _dueDate = picked;
          _dueDateController.text = DateFormat('dd/MM/yyyy').format(picked);
        }
      });
    }
  }
  
  void _switchToManualMode() {
    setState(() {
      _isAIGenerating = false;
    });
  }
  
  void _switchToAIMode() {
    setState(() {
      _isAIGenerating = true;
    });
  }
  
  Future<void> _saveManualClient() async {
    if (_clientFormKey.currentState!.validate()) {
      final clientProvider = Provider.of<ClientProvider>(context, listen: false);
      
      final newClient = Client(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _clientNameController.text,
        email: _clientEmailController.text,
        phone: _clientPhoneController.text,
        address: _clientAddressController.text,
        company: '',
        website: '',
        notes: '',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      await clientProvider.addClient(newClient);
      
      setState(() {
        _selectedClient = newClient;
        _showManualClientForm = false;
        
        // Clear manual client form
        _clientNameController.clear();
        _clientEmailController.clear();
        _clientPhoneController.clear();
        _clientAddressController.clear();
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Client saved successfully'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
  
  Future<void> _generateWithAI(String businessType) async {
    final aiProvider = Provider.of<AIProvider>(context, listen: false);
    
    final response = await aiProvider.generateInvoiceContent(
      businessType: businessType,
      client: _selectedClient,
      items: _items,
    );
    
    if (response.success && response.content != null) {
      // Parse AI response and populate fields
      _parseAIResponse(response.content!);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('AI generation failed: ${response.error}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  
  void _parseAIResponse(String content) {
    // Parse AI response and update form
    setState(() {
      _aiGeneratedNotes = content;
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('AI suggestions generated successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }
  
  Future<void> _generateItemSuggestions() async {
    final aiProvider = Provider.of<AIProvider>(context, listen: false);
    
    final response = await aiProvider.generateItemSuggestions(
      businessType: 'services',
    );
    
    if (response.success && response.content != null) {
      // Parse and add suggested items
      _addSuggestedItems(response.content!);
    }
  }
  
  void _addSuggestedItems(String content) {
    // Parse content and add items
    final newItem = InvoiceItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: 'Suggested Service',
      description: 'AI suggested service',
      quantity: 1,
      unitPrice: 100.0,
      unit: 'hour',
    );
    
    setState(() {
      _items.add(newItem);
    });
  }
  
  void _regenerateNotes() async {
    final aiProvider = Provider.of<AIProvider>(context, listen: false);
    
    final response = await aiProvider.generateInvoiceNotes(
      client: _selectedClient,
      items: _items,
      total: _calculateSubtotal(),
    );
    
    if (response.success && response.content != null) {
      setState(() {
        _aiGeneratedNotes = response.content;
      });
    }
  }
  
  void _showAddItemDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Add Item'),
          content: SingleChildScrollView(
            child: Form(
              key: _itemsKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomTextField(
                    label: 'Item Name',
                    controller: _itemNameController,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Required';
                      return null;
                    },
                  ),
                  SizedBox(height: 12),
                  CustomTextField(
                    label: 'Description',
                    controller: _itemDescController,
                  ),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Quantity',
                          controller: _itemQtyController,
                          keyboardType: TextInputType.numberWithOptions(decimal: true),
                          validator: (value) {
                            if (value == null || value.isEmpty) return 'Required';
                            if (double.tryParse(value) == null) return 'Invalid';
                            return null;
                          },
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          label: 'Unit',
                          controller: _itemUnitController,
                          hintText: 'e.g., hours, pcs',
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12),
                  CustomTextField(
                    label: 'Unit Price',
                    controller: _itemPriceController,
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    prefixText: '\$',
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Required';
                      if (double.tryParse(value) == null) return 'Invalid';
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (_itemsKey.currentState!.validate()) {
                  _addItem();
                  Navigator.pop(context);
                }
              },
              child: Text('Add'),
            ),
          ],
        );
      },
    );
  }
  
  void _addItem() {
    final newItem = InvoiceItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _itemNameController.text,
      description: _itemDescController.text,
      quantity: double.parse(_itemQtyController.text),
      unitPrice: double.parse(_itemPriceController.text),
      unit: _itemUnitController.text.isNotEmpty ? _itemUnitController.text : null,
    );
    
    setState(() {
      _items.add(newItem);
    });
    
    // Clear controllers
    _itemNameController.clear();
    _itemDescController.clear();
    _itemQtyController.text = '1';
    _itemPriceController.clear();
    _itemUnitController.clear();
  }
  
  void _removeItem(InvoiceItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove Item'),
        content: Text('Remove "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _items.remove(item);
              });
              Navigator.pop(context);
            },
            child: Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
  
  void _editItem(InvoiceItem item) {
    _itemNameController.text = item.name;
    _itemDescController.text = item.description;
    _itemQtyController.text = item.quantity.toString();
    _itemPriceController.text = item.unitPrice.toString();
    _itemUnitController.text = item.unit ?? '';
    
    _showAddItemDialog();
    
    // Remove old item
    setState(() {
      _items.remove(item);
    });
  }
  
  Future<void> _saveInvoice() async {
    // Check if we have a client selected or manually entered
    Client? clientToUse = _selectedClient;
    
    // If no client is selected but manual form is filled, validate it
    if (clientToUse == null && _showManualClientForm) {
      if (_clientFormKey.currentState!.validate()) {
        // Create a temporary client for the invoice
        clientToUse = Client(
          id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
          name: _clientNameController.text,
          email: _clientEmailController.text,
          phone: _clientPhoneController.text,
          address: _clientAddressController.text,
          company: '',
          website: '',
          notes: '',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
      } else {
        // Show error if manual form is not valid
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please fill in client information'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }
    
    // If still no client, show error
    if (clientToUse == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select or add a client'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    // Validate the main form
    if (_formKey.currentState!.validate()) {
      final invoiceProvider = Provider.of<InvoiceProvider>(context, listen: false);
      
      final invoice = Invoice(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        invoiceNumber: 'INV-${DateTime.now().millisecondsSinceEpoch ~/ 1000}',
        client: clientToUse,
        issueDate: _issueDate,
        dueDate: _dueDate,
        items: List.from(_items),
        taxRate: double.tryParse(_taxController.text) ?? 0,
        discount: double.tryParse(_discountController.text) ?? 0,
        notes: _notesController.text,
        status: InvoiceStatus.draft,
        payments: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        aiGeneratedNotes: _aiGeneratedNotes,
        preferredPaymentMethod: _selectedPaymentMethod,
      );
      
      await invoiceProvider.addInvoice(invoice);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Invoice created successfully'),
          backgroundColor: Colors.green,
        ),
      );
      
      Navigator.pop(context);
    }
  }
}