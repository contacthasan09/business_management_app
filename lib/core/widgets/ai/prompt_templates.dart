// lib/core/widgets/ai/prompt_templates.dart
class PromptTemplates {
  // Invoice Generation Templates
  static Map<String, String> invoiceTemplates = {
    'professional': '''
Generate a professional invoice for [BUSINESS_TYPE] business.

Include:
1. Professional greeting
2. Clear description of services/products
3. Payment terms and conditions
4. Contact information
5. Thank you note

Make it formal and business-appropriate.
''',

    'friendly': '''
Create a friendly invoice for [CLIENT_NAME].

Include:
1. Warm greeting using client's name
2. Simple, clear description of what was provided
3. Easy-to-understand payment instructions
4. Personal thank you message
5. Offer for future service

Make it approachable and customer-friendly.
''',

    'detailed': '''
Generate a detailed invoice with comprehensive descriptions.

Include:
1. Executive summary
2. Itemized breakdown with specifications
3. Timeline of services
4. Detailed payment terms
5. Next steps and follow-up
6. Support contact details

Make it thorough and informative.
''',

    'simple': '''
Create a simple, clean invoice.

Include:
1. Basic service description
2. Clear pricing
3. Payment due date
4. Contact for questions

Keep it minimal and easy to read.
''',

    'legal': '''
Generate a legally comprehensive invoice.

Include:
1. Formal legal language
2. Terms and conditions
3. Late payment penalties
4. Dispute resolution
5. Governing law
6. Signatures if needed

Make it legally sound and protective.
''',
  };

  // Email Templates
  static Map<String, String> emailTemplates = {
    'payment_reminder': '''
Subject: Friendly Reminder: Invoice [INVOICE_NUMBER] Due [DUE_DATE]

Dear [CLIENT_NAME],

I hope this email finds you well.

This is a friendly reminder that invoice [INVOICE_NUMBER] for [AMOUNT] is due on [DUE_DATE].

Invoice Details:
- Invoice Number: [INVOICE_NUMBER]
- Amount Due: [AMOUNT]
- Due Date: [DUE_DATE]

Payment Methods:
1. Bank Transfer: [BANK_DETAILS]
2. Credit Card: [PAYMENT_LINK]
3. Check: Mail to [ADDRESS]

If you've already made the payment, please disregard this reminder.

Please don't hesitate to reach out if you have any questions or need assistance.

Best regards,
[YOUR_NAME]
[YOUR_COMPANY]
''',

    'thank_you': '''
Subject: Thank You for Your Payment - Invoice [INVOICE_NUMBER]

Dear [CLIENT_NAME],

Thank you for your prompt payment of invoice [INVOICE_NUMBER] for [AMOUNT].

We've successfully received your payment on [PAYMENT_DATE].

Payment Details:
- Invoice Number: [INVOICE_NUMBER]
- Amount Paid: [AMOUNT]
- Payment Date: [PAYMENT_DATE]
- Payment Method: [PAYMENT_METHOD]

We truly appreciate your business and look forward to serving you again in the future.

If you need any further assistance or have questions about our services, please don't hesitate to contact us.

Best regards,
[YOUR_NAME]
[YOUR_COMPANY]
''',

    'new_invoice': '''
Subject: New Invoice [INVOICE_NUMBER] from [YOUR_COMPANY]

Dear [CLIENT_NAME],

I hope you're having a great day.

Attached is your invoice [INVOICE_NUMBER] for the services/products provided.

Invoice Details:
- Invoice Number: [INVOICE_NUMBER]
- Issue Date: [ISSUE_DATE]
- Due Date: [DUE_DATE]
- Total Amount: [AMOUNT]

You can view and download the invoice here: [INVOICE_LINK]

Payment Options:
1. Online Payment: [PAYMENT_LINK]
2. Bank Transfer: [BANK_DETAILS]
3. Check: [ADDRESS]

If you have any questions about this invoice, please reply to this email.

Thank you for your business!

Best regards,
[YOUR_NAME]
[YOUR_COMPANY]
''',

    'overdue_notice': '''
Subject: Urgent: Invoice [INVOICE_NUMBER] Overdue

Dear [CLIENT_NAME],

This notice is to inform you that invoice [INVOICE_NUMBER] for [AMOUNT] is now [DAYS_OVERDUE] days overdue.

Overdue Details:
- Invoice Number: [INVOICE_NUMBER]
- Original Due Date: [DUE_DATE]
- Days Overdue: [DAYS_OVERDUE]
- Amount Due: [AMOUNT]
- Late Fee (if applicable): [LATE_FEE]

Please arrange payment immediately to avoid:
1. Additional late fees
2. Service interruption
3. Collection procedures

To make a payment:
- Online: [PAYMENT_LINK]
- Bank Transfer: [BANK_DETAILS]
- Phone: [PHONE_NUMBER]

If you're experiencing difficulties, please contact us immediately to discuss payment options.

Sincerely,
[YOUR_NAME]
[YOUR_COMPANY]
''',
  };

  // Item Description Templates
  static Map<String, String> itemDescriptionTemplates = {
    'service_hour': 'Professional services rendered at an hourly rate. Includes consultation, implementation, and support.',
    'project_fee': 'Complete project delivery including planning, execution, and final delivery.',
    'product_sale': 'High-quality product with warranty and support included.',
    'maintenance': 'Regular maintenance service to ensure optimal performance and longevity.',
    'consultation': 'Expert consultation session with actionable insights and recommendations.',
    'training': 'Comprehensive training session with materials and follow-up support.',
    'setup_fee': 'Initial setup and configuration service for optimal operation.',
    'subscription': 'Monthly/Annual subscription service with continuous updates and support.',
  };

  // Payment Terms Templates
  static Map<String, String> paymentTermsTemplates = {
    'net_30': 'Payment is due within 30 days of invoice date. Late payments may incur additional fees.',
    'net_15': 'Payment is due within 15 days of invoice date. 2% discount for payment within 7 days.',
    'due_on_receipt': 'Payment is due upon receipt of this invoice.',
    'installments': 'Payment can be made in [NUMBER] installments. First installment due upon receipt.',
    'retainer': 'Monthly retainer fee due on the first of each month for services rendered.',
    'milestone': 'Payment due upon completion of specified project milestones.',
  };

  // Helper Methods
  static String getInvoiceTemplate(String type, Map<String, String> variables) {
    String template = invoiceTemplates[type] ?? invoiceTemplates['professional']!;
    
    variables.forEach((key, value) {
      template = template.replaceAll('[$key]', value);
    });
    
    return template;
  }

  static String getEmailTemplate(String type, Map<String, String> variables) {
    String template = emailTemplates[type] ?? emailTemplates['payment_reminder']!;
    
    variables.forEach((key, value) {
      template = template.replaceAll('[$key]', value);
    });
    
    return template;
  }

  static String getItemDescription(String itemType, Map<String, String> variables) {
    String template = itemDescriptionTemplates[itemType] ?? 
                     itemDescriptionTemplates['service_hour']!;
    
    variables.forEach((key, value) {
      template = template.replaceAll('[$key]', value);
    });
    
    return template;
  }

  static String getPaymentTerms(String termsType, Map<String, String> variables) {
    String template = paymentTermsTemplates[termsType] ?? 
                     paymentTermsTemplates['net_30']!;
    
    variables.forEach((key, value) {
      template = template.replaceAll('[$key]', value);
    });
    
    return template;
  }

  // Custom Template Builder
  static String buildCustomPrompt({
    required String baseTemplate,
    required Map<String, dynamic> variables,
    List<String>? sections,
    String? tone,
    int? wordLimit,
  }) {
    String prompt = baseTemplate;
    
    // Add variables
    variables.forEach((key, value) {
      prompt = prompt.replaceAll('{{$key}}', value.toString());
    });
    
    // Add sections if specified
    if (sections != null) {
      prompt += '\n\nInclude these sections:\n';
      sections.asMap().forEach((index, section) {
        prompt += '${index + 1}. $section\n';
      });
    }
    
    // Add tone instructions
    if (tone != null) {
      prompt += '\n\nTone: $tone';
    }
    
    // Add word limit
    if (wordLimit != null) {
      prompt += '\n\nWord limit: Approximately $wordLimit words';
    }
    
    return prompt;
  }
}