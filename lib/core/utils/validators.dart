// lib/core/utils/validators.dart
class Validators {
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
    );
    
    if (!emailRegex.hasMatch(value)) {
      return 'Enter a valid email address';
    }
    
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }
    
    final phoneRegex = RegExp(
      r'^[+]?[0-9]{10,15}$'
    );
    
    if (!phoneRegex.hasMatch(value.replaceAll(RegExp(r'[\s\-()]'), ''))) {
      return 'Enter a valid phone number';
    }
    
    return null;
  }

  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? validateAmount(String? value) {
    if (value == null || value.isEmpty) {
      return 'Amount is required';
    }
    
    final amount = double.tryParse(value);
    if (amount == null) {
      return 'Enter a valid number';
    }
    
    if (amount <= 0) {
      return 'Amount must be greater than 0';
    }
    
    if (amount > 1000000) {
      return 'Amount cannot exceed \$1,000,000';
    }
    
    return null;
  }

  static String? validatePercentage(String? value) {
    if (value == null || value.isEmpty) {
      return 'Percentage is required';
    }
    
    final percentage = double.tryParse(value);
    if (percentage == null) {
      return 'Enter a valid number';
    }
    
    if (percentage < 0 || percentage > 100) {
      return 'Percentage must be between 0 and 100';
    }
    
    return null;
  }

  static String? validateQuantity(String? value) {
    if (value == null || value.isEmpty) {
      return 'Quantity is required';
    }
    
    final quantity = double.tryParse(value);
    if (quantity == null) {
      return 'Enter a valid number';
    }
    
    if (quantity <= 0) {
      return 'Quantity must be greater than 0';
    }
    
    if (quantity > 10000) {
      return 'Quantity cannot exceed 10,000';
    }
    
    return null;
  }

  static String? validateDate(DateTime? value, String fieldName) {
    if (value == null) {
      return '$fieldName is required';
    }
    
    if (value.isAfter(DateTime(2100, 1, 1))) {
      return '$fieldName cannot be after 2100';
    }
    
    if (value.isBefore(DateTime(2000, 1, 1))) {
      return '$fieldName cannot be before 2000';
    }
    
    return null;
  }

  static String? validateDueDate(DateTime issueDate, DateTime? dueDate) {
    if (dueDate == null) {
      return 'Due date is required';
    }
    
    if (dueDate.isBefore(issueDate)) {
      return 'Due date cannot be before issue date';
    }
    
    if (dueDate.difference(issueDate).inDays > 365) {
      return 'Due date cannot be more than 1 year from issue date';
    }
    
    return null;
  }

  static String? validateTaxId(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Tax ID is optional
    }
    
    if (value.length < 9 || value.length > 15) {
      return 'Tax ID must be 9-15 characters';
    }
    
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }
    
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number';
    }
    
    return null;
  }

  static String? validateUrl(String? value) {
    if (value == null || value.isEmpty) {
      return null; // URL is optional
    }
    
    final urlRegex = RegExp(
      r'^(https?:\/\/)?([\da-z\.-]+)\.([a-z\.]{2,6})([\/\w \.-]*)*\/?$'
    );
    
    if (!urlRegex.hasMatch(value)) {
      return 'Enter a valid URL';
    }
    
    return null;
  }

  static List<String> validateInvoiceItems(List<dynamic> items) {
    final errors = <String>[];
    
    if (items.isEmpty) {
      errors.add('At least one item is required');
    }
    
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      if (item.name == null || item.name!.isEmpty) {
        errors.add('Item ${i + 1}: Name is required');
      }
      if (item.quantity == null || item.quantity! <= 0) {
        errors.add('Item ${i + 1}: Quantity must be greater than 0');
      }
      if (item.unitPrice == null || item.unitPrice! <= 0) {
        errors.add('Item ${i + 1}: Unit price must be greater than 0');
      }
    }
    
    return errors;
  }
}