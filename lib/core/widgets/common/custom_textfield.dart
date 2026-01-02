// lib/core/widgets/common/custom_textfield.dart
import 'package:flutter/material.dart';
import '../../../config/constants.dart';
import '../../../core/utils/validators.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String label;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? prefixText;
  final String? suffixText;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final TextCapitalization textCapitalization;
  final bool showCounter;
  final EdgeInsetsGeometry? contentPadding;
  final InputBorder? border;
  final InputBorder? enabledBorder;
  final InputBorder? focusedBorder;
  final InputBorder? errorBorder;
  final InputBorder? focusedErrorBorder;
  final Color? fillColor;
  final bool filled;
  final TextAlign textAlign;
  final double borderRadius;

  const CustomTextField({
    Key? key,
    this.controller,
    required this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.keyboardType,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.prefixIcon,
    this.suffixIcon,
    this.prefixText,
    this.suffixText,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.textInputAction,
    this.focusNode,
    this.textCapitalization = TextCapitalization.none,
    this.showCounter = false,
    this.contentPadding,
    this.border,
    this.enabledBorder,
    this.focusedBorder,
    this.errorBorder,
    this.focusedErrorBorder,
    this.fillColor,
    this.filled = true,
    this.textAlign = TextAlign.start,
    this.borderRadius = 10,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      enabled: enabled,
      readOnly: readOnly,
      autofocus: autofocus,
      maxLines: maxLines,
      minLines: minLines,
      maxLength: maxLength,
      validator: validator,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      onTap: onTap,
      textInputAction: textInputAction,
      focusNode: focusNode,
      textCapitalization: textCapitalization,
      textAlign: textAlign,
      style: TextStyle(
        color: enabled ? theme.textTheme.bodyLarge?.color : theme.disabledColor,
        fontSize: 16,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        helperText: helperText,
        errorText: errorText,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        prefixText: prefixText,
        suffixText: suffixText,
        counterText: showCounter ? null : '',
        contentPadding: contentPadding ??
            EdgeInsets.symmetric(
              horizontal: 16,
              vertical: maxLines != null && maxLines! > 1 ? 12 : 0,
            ),
        border: border ??
            OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: BorderSide(
                color: theme.dividerColor,
                width: 1,
              ),
            ),
        enabledBorder: enabledBorder ??
            OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: BorderSide(
                color: theme.dividerColor,
                width: 1,
              ),
            ),
        focusedBorder: focusedBorder ??
            OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: BorderSide(
                color: theme.primaryColor,
                width: 2,
              ),
            ),
        errorBorder: errorBorder ??
            OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: BorderSide(
                color: theme.colorScheme.error,
                width: 1,
              ),
            ),
        focusedErrorBorder: focusedErrorBorder ??
            OutlineInputBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              borderSide: BorderSide(
                color: theme.colorScheme.error,
                width: 2,
              ),
            ),
        filled: filled,
        fillColor: fillColor ?? theme.inputDecorationTheme.fillColor,
        labelStyle: TextStyle(
          color: theme.hintColor,
          fontSize: 16,
        ),
        hintStyle: TextStyle(
          color: theme.hintColor,
          fontSize: 16,
        ),
        helperStyle: TextStyle(
          color: theme.hintColor,
          fontSize: 12,
        ),
        errorStyle: TextStyle(
          color: theme.colorScheme.error,
          fontSize: 12,
        ),
      ),
    );
  }
}

// Email Text Field
class EmailTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool enabled;

  const EmailTextField({
    Key? key,
    required this.controller,
    this.label = 'Email',
    this.enabled = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: controller,
      label: label,
      keyboardType: TextInputType.emailAddress,
      enabled: enabled,
      prefixIcon: Icon(Icons.email),
      validator: Validators.validateEmail,
    );
  }
}

// Phone Text Field
class PhoneTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;

  const PhoneTextField({
    Key? key,
    required this.controller,
    this.label = 'Phone',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: controller,
      label: label,
      keyboardType: TextInputType.phone,
      prefixIcon: Icon(Icons.phone),
      validator: Validators.validatePhone,
    );
  }
}

// Amount Text Field
class AmountTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? currencySymbol;
  final bool enabled;

  const AmountTextField({
    Key? key,
    required this.controller,
    this.label = 'Amount',
    this.currencySymbol = '\$',
    this.enabled = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: controller,
      label: label,
      keyboardType: TextInputType.numberWithOptions(decimal: true),
      enabled: enabled,
      prefixText: currencySymbol,
      prefixIcon: Icon(Icons.attach_money),
      validator: Validators.validateAmount,
    );
  }
}

// Percentage Text Field
class PercentageTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool enabled;

  const PercentageTextField({
    Key? key,
    required this.controller,
    this.label = 'Percentage',
    this.enabled = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: controller,
      label: label,
      keyboardType: TextInputType.numberWithOptions(decimal: true),
      enabled: enabled,
      suffixText: '%',
      prefixIcon: Icon(Icons.percent),
      validator: Validators.validatePercentage,
    );
  }
}

// Date Text Field
class DateTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final VoidCallback onTap;

  const DateTextField({
    Key? key,
    required this.controller,
    required this.label,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: controller,
      label: label,
      readOnly: true,
      onTap: onTap,
      prefixIcon: Icon(Icons.calendar_today),
    );
  }
}

// Search Text Field
class SearchTextField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hintText;

  const SearchTextField({
    Key? key,
    required this.controller,
    required this.onChanged,
    this.hintText = 'Search...',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: controller,
      label: '',
      hintText: hintText,
      onChanged: onChanged,
      prefixIcon: Icon(Icons.search),
      filled: false,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(25),
        borderSide: BorderSide(
          color: Theme.of(context).dividerColor,
          width: 1,
        ),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    );
  }
}

// Multi-line Text Field
class MultiLineTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final int maxLines;

  const MultiLineTextField({
    Key? key,
    required this.controller,
    required this.label,
    this.maxLines = 3,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: controller,
      label: label,
      maxLines: maxLines,
      minLines: maxLines,
      keyboardType: TextInputType.multiline,
      textCapitalization: TextCapitalization.sentences,
    );
  }
}