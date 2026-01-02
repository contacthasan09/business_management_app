// lib/core/widgets/ai/ai_suggestion.dart
import 'package:flutter/material.dart';


class AIAssistant extends StatelessWidget {
  final Function(String) onGenerate;  // Changed to accept String parameter
  final bool isLoading;
  final int? usageRemaining;  // Changed to int?
  final String? customPrompt;

  const AIAssistant({
    Key? key,
    required this.onGenerate,
    this.isLoading = false,
    this.usageRemaining,
    this.customPrompt,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.blue.withOpacity(0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.blue.withOpacity(0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_awesome, color: Colors.blue, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'AI Assistant',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[800],
                      ),
                    ),
                  ],
                ),
                if (usageRemaining != null)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$usageRemaining uses left',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ),
              ],
            ),
            
            SizedBox(height: 12),
            
            Text(
              'Generate professional notes, suggestions, or descriptions using AI.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
            
            SizedBox(height: 16),
            
            if (customPrompt != null) ...[
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.withOpacity(0.1)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lightbulb_outline, size: 16, color: Colors.orange),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        customPrompt!,
                        style: TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16),
            ],
            
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isLoading ? null : () {
          onGenerate(customPrompt ?? '');
        },
                    icon: isLoading
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(Icons.auto_awesome, size: 20),
                    label: Text(
                      isLoading ? 'Generating...' : 'Generate with AI',
                      style: TextStyle(fontSize: 14),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 8),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.info_outline, size: 12, color: Colors.grey),
                SizedBox(width: 4),
                Text(
                  'Uses advanced AI to create professional content',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Quick AI Actions Bar
class AIQuickActions extends StatelessWidget {
  final Function(String) onActionSelected;

  const AIQuickActions({Key? key, required this.onActionSelected}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final actions = [
      {
        'icon': Icons.description,
        'label': 'Notes',
        'type': 'notes',
      },
      {
        'icon': Icons.format_list_bulleted,
        'label': 'Items',
        'type': 'items',
      },
      {
        'icon': Icons.article,
        'label': 'Description',
        'type': 'description',
      },
      {
        'icon': Icons.receipt_long,
        'label': 'Terms',
        'type': 'terms',
      },
    ];

    return Container(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick AI Actions',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: actions.map((action) {
                return Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: ActionChip(
                    avatar: Icon(action['icon'] as IconData, size: 16),
                    label: Text(action['label'] as String),
                    onPressed: () => onActionSelected(action['type'] as String),
                    backgroundColor: Colors.blue.withOpacity(0.1),
                    labelStyle: TextStyle(color: Colors.blue),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// AI Loading Overlay
class AILoadingOverlay extends StatelessWidget {
  final String message;

  const AILoadingOverlay({Key? key, this.message = 'AI is generating...'}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.5),
      child: Center(
        child: Container(
          width: 200,
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
              ),
              SizedBox(height: 16),
              Text(
                message,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AISuggestionCard extends StatelessWidget {
  final String title;
  final String description;
  final String suggestion;
  final VoidCallback onApply;
  final VoidCallback onRegenerate;
  final bool isLoading;

  const AISuggestionCard({
    Key? key,
    required this.title,
    required this.description,
    required this.suggestion,
    required this.onApply,
    required this.onRegenerate,
    this.isLoading = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.blue.withOpacity(0.05),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[800],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'AI Suggestion',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 8),
            
            Text(
              description,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            
            SizedBox(height: 12),
            
            // Suggestion Box
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lightbulb, size: 16, color: Colors.orange),
                      SizedBox(width: 8),
                      Text(
                        'Suggestion:',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    suggestion,
                    style: TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
            
            SizedBox(height: 16),
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onApply,
                    icon: Icon(Icons.check, size: 18),
                    label: Text('Apply'),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.green),
                      foregroundColor: Colors.green,
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isLoading ? null : onRegenerate,
                    icon: isLoading
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.blue,
                            ),
                          )
                        : Icon(Icons.refresh, size: 18),
                    label: Text(isLoading ? 'Regenerating...' : 'Regenerate'),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.blue),
                      foregroundColor: Colors.blue,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// AI Suggestions for Items
class AIItemSuggestions extends StatefulWidget {
  final ValueChanged<List<String>> onItemsSelected;
  final String businessType;

  const AIItemSuggestions({
    Key? key,
    required this.onItemsSelected,
    required this.businessType,
  }) : super(key: key);

  @override
  _AIItemSuggestionsState createState() => _AIItemSuggestionsState();
}

class _AIItemSuggestionsState extends State<AIItemSuggestions> {
  final Map<String, List<String>> _suggestedItems = {
    'services': [
      'Consultation Hour',
      'Project Management',
      'Technical Support',
      'Training Session',
      'Maintenance Service',
    ],
    'consulting': [
      'Strategy Session',
      'Business Analysis',
      'Market Research',
      'Implementation Support',
      'Monthly Retainer',
    ],
    'retail': [
      'Product Sales',
      'Shipping & Handling',
      'Gift Wrapping',
      'Installation Service',
      'Warranty Extension',
    ],
    'freelance': [
      'Hourly Development',
      'Project Deliverable',
      'Consultation Call',
      'Content Creation',
      'Design Revision',
    ],
    'contractor': [
      'Labor Hours',
      'Materials',
      'Equipment Rental',
      'Permit Fees',
      'Cleanup Service',
    ],
    'restaurant': [
      'Food Items',
      'Beverages',
      'Catering Service',
      'Delivery Fee',
      'Service Charge',
    ],
    'other': [
      'Service Fee',
      'Product Cost',
      'Setup Charge',
      'Monthly Subscription',
      'One-time Payment',
    ],
  };

  final Set<String> _selectedItems = {};

  @override
  Widget build(BuildContext context) {
    final items = _suggestedItems[widget.businessType] ?? 
                  _suggestedItems['other']!;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome, color: Colors.blue, size: 20),
                SizedBox(width: 8),
                Text(
                  'AI Suggested Items for ${widget.businessType}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            
            SizedBox(height: 8),
            
            Text(
              'Select items to add to your invoice:',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            
            SizedBox(height: 12),
            
            // Items Grid
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: items.map((item) {
                final isSelected = _selectedItems.contains(item);
                return FilterChip(
                  label: Text(item),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedItems.add(item);
                      } else {
                        _selectedItems.remove(item);
                      }
                    });
                    widget.onItemsSelected(_selectedItems.toList());
                  },
                  selectedColor: Colors.blue.withOpacity(0.2),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.blue : null,
                  ),
                  checkmarkColor: Colors.blue,
                );
              }).toList(),
            ),
            
            if (_selectedItems.isNotEmpty) ...[
              SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    widget.onItemsSelected(_selectedItems.toList());
                  },
                  icon: Icon(Icons.add, size: 18),
                  label: Text('Add ${_selectedItems.length} Items'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// AI Description Generator
class AIDescriptionGenerator extends StatefulWidget {
  final ValueChanged<String> onDescriptionGenerated;
  final String? initialText;

  const AIDescriptionGenerator({
    Key? key,
    required this.onDescriptionGenerated,
    this.initialText,
  }) : super(key: key);

  @override
  _AIDescriptionGeneratorState createState() => _AIDescriptionGeneratorState();
}

class _AIDescriptionGeneratorState extends State<AIDescriptionGenerator> {
  final TextEditingController _descriptionController = TextEditingController();
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialText != null) {
      _descriptionController.text = widget.initialText!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Description',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: _isGenerating ? null : _generateDescription,
              icon: _isGenerating
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : Icon(Icons.auto_awesome, size: 16),
              label: Text(_isGenerating ? 'Generating...' : 'AI Generate'),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              ),
            ),
          ],
        ),
        
        SizedBox(height: 8),
        
        TextField(
          controller: _descriptionController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Enter description or let AI generate one...',
            border: OutlineInputBorder(),
          ),
          onChanged: widget.onDescriptionGenerated,
        ),
        
        SizedBox(height: 8),
        
        // Quick Suggestions
        Text(
          'Quick suggestions:',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            ActionChip(
              label: Text('Professional'),
              onPressed: () => _applyQuickSuggestion('Professional'),
              backgroundColor: Colors.grey[100],
            ),
            ActionChip(
              label: Text('Detailed'),
              onPressed: () => _applyQuickSuggestion('Detailed'),
              backgroundColor: Colors.grey[100],
            ),
            ActionChip(
              label: Text('Concise'),
              onPressed: () => _applyQuickSuggestion('Concise'),
              backgroundColor: Colors.grey[100],
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _generateDescription() async {
    setState(() {
      _isGenerating = true;
    });

    // Simulate AI generation
    await Future.delayed(Duration(seconds: 2));

    final generatedText = '''
Thank you for your business! We appreciate the opportunity to serve you.

Services provided include professional consultation and implementation support. 
Payment terms: Net 30 days. Please make payment by the due date to avoid late fees.

For any questions or concerns, please contact our support team.
''';

    setState(() {
      _descriptionController.text = generatedText;
      _isGenerating = false;
    });

    widget.onDescriptionGenerated(generatedText);
  }

  void _applyQuickSuggestion(String type) {
    String suggestion = '';
    
    switch (type) {
      case 'Professional':
        suggestion = 'Professional services rendered as per agreement.';
        break;
      case 'Detailed':
        suggestion = 'Detailed breakdown of services provided with specifications and deliverables.';
        break;
      case 'Concise':
        suggestion = 'Services provided. Thank you for your business.';
        break;
    }
    
    _descriptionController.text = suggestion;
    widget.onDescriptionGenerated(suggestion);
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }
}