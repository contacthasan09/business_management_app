// lib/core/models/ai_prompt.dart
class AIPrompt {
  final String prompt;
  final Map<String, dynamic> variables;
  final PromptType type;

  AIPrompt({
    required this.prompt,
    required this.variables,
    required this.type,
  });

  factory AIPrompt.invoiceDescription({
    required String clientName,
    required List<String> services,
    required double totalAmount,
    String? specialRequirements,
    String? businessType,
  }) {
    return AIPrompt(
      type: PromptType.invoiceDescription,
      variables: {
        'clientName': clientName,
        'services': services,
        'totalAmount': totalAmount,
        'specialRequirements': specialRequirements,
        'businessType': businessType,
      },
      prompt: '''
Generate a professional invoice description for:
Client: $clientName
Services: ${services.join(', ')}
Total Amount: \$$totalAmount
${specialRequirements != null ? 'Special Requirements: $specialRequirements' : ''}
${businessType != null ? 'Business Type: $businessType' : ''}

Make it professional, clear, and include terms of payment. Return only the description text.
''',
    );
  }

  factory AIPrompt.paymentReminder({
    required String clientName,
    required String invoiceNumber,
    required double amountDue,
    required DateTime dueDate,
    String? previousReminders,
    String? relationship,
  }) {
    return AIPrompt(
      type: PromptType.paymentReminder,
      variables: {
        'clientName': clientName,
        'invoiceNumber': invoiceNumber,
        'amountDue': amountDue,
        'dueDate': dueDate,
        'previousReminders': previousReminders,
        'relationship': relationship,
      },
      prompt: '''
Generate a professional payment reminder email for:
Client: $clientName
Invoice: $invoiceNumber
Amount Due: \$$amountDue
Due Date: ${dueDate.toLocal()}
${previousReminders != null ? 'Previous Reminders: $previousReminders' : ''}
${relationship != null ? 'Client Relationship: $relationship' : ''}

Make it polite but firm, include payment options, and maintain good client relationship. Return only the email body.
''',
    );
  }

  factory AIPrompt.professionalEmail({
    required String purpose,
    required String clientName,
    required Map<String, dynamic> details,
    String? tone,
  }) {
    return AIPrompt(
      type: PromptType.professionalEmail,
      variables: {
        'purpose': purpose,
        'clientName': clientName,
        'details': details,
        'tone': tone,
      },
      prompt: '''
Generate a professional email for: $purpose
Client: $clientName
Details: $details
${tone != null ? 'Tone: $tone' : 'Tone: Professional and friendly'}

Return only the email body with appropriate subject line.
''',
    );
  }

  factory AIPrompt.batchItemDescriptions(List<String> itemNames) {
    return AIPrompt(
      type: PromptType.batchItemDescriptions,
      variables: {'itemNames': itemNames},
      prompt: '''
Generate professional descriptions for these items:
${itemNames.map((name) => '- $name').join('\n')}

Return as JSON object where key is item name and value is description.
Format: {"item1": "description1", "item2": "description2"}
''',
    );
  }

  factory AIPrompt.invoiceNotes({
    required String clientName,
    required List<String> items,
    required double total,
    String? specialInstructions,
  }) {
    return AIPrompt(
      type: PromptType.invoiceNotes,
      variables: {
        'clientName': clientName,
        'items': items,
        'total': total,
        'specialInstructions': specialInstructions,
      },
      prompt: '''
Generate professional invoice notes for:
Client: $clientName
Items/Services: ${items.join(', ')}
Total: \$$total
${specialInstructions != null ? 'Special Instructions: $specialInstructions' : ''}

Include: Thank you note, payment terms, contact information.
Return only the notes text.
''',
    );
  }

  @override
  String toString() {
    return prompt;
  }
}

enum PromptType {
  invoiceDescription,
  paymentReminder,
  professionalEmail,
  batchItemDescriptions,
  invoiceNotes,
  other,
}