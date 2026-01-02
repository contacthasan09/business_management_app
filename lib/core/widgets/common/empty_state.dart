// lib/core/widgets/common/empty_state.dart
import 'package:flutter/material.dart';
import '../../../config/constants.dart';

class EmptyState extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final Color? iconColor;
  final double iconSize;
  final Widget? actionButton;
  final EdgeInsetsGeometry padding;

  const EmptyState({
    Key? key,
    required this.title,
    required this.message,
    this.icon = Icons.inbox,
    this.iconColor,
    this.iconSize = 64,
    this.actionButton,
    this.padding = const EdgeInsets.all(40),
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Padding(
      padding: padding,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: iconSize,
            color: iconColor ?? theme.disabledColor,
          ),
          SizedBox(height: 24),
          Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.disabledColor,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12),
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.hintColor,
            ),
            textAlign: TextAlign.center,
          ),
          if (actionButton != null) ...[
            SizedBox(height: 24),
            actionButton!,
          ],
        ],
      ),
    );
  }
}

// Empty invoices state
class EmptyInvoicesState extends StatelessWidget {
  final VoidCallback onCreateInvoice;

  const EmptyInvoicesState({
    Key? key,
    required this.onCreateInvoice,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: 'No Invoices Yet',
      message: 'Create your first invoice to get started with professional invoice management.',
      icon: Icons.receipt_long,
      actionButton: ElevatedButton.icon(
        onPressed: onCreateInvoice,
        icon: Icon(Icons.add),
        label: Text('Create First Invoice'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }
}

// Empty clients state
class EmptyClientsState extends StatelessWidget {
  final VoidCallback onAddClient;

  const EmptyClientsState({
    Key? key,
    required this.onAddClient,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: 'No Clients Yet',
      message: 'Add your first client to start creating invoices and managing payments.',
      icon: Icons.people,
      actionButton: ElevatedButton.icon(
        onPressed: onAddClient,
        icon: Icon(Icons.person_add),
        label: Text('Add First Client'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }
}

// Empty items state
class EmptyItemsState extends StatelessWidget {
  final VoidCallback onAddItem;

  const EmptyItemsState({
    Key? key,
    required this.onAddItem,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: 'No Items Yet',
      message: 'Add products or services to quickly create invoices with pre-defined items.',
      icon: Icons.shopping_cart,
      actionButton: ElevatedButton.icon(
        onPressed: onAddItem,
        icon: Icon(Icons.add),
        label: Text('Add First Item'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }
}

// Empty search state
class EmptySearchState extends StatelessWidget {
  final String query;

  const EmptySearchState({
    Key? key,
    required this.query,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: 'No Results Found',
      message: 'No items found for "$query". Try searching with different keywords.',
      icon: Icons.search_off,
    );
  }
}

// Empty payments state
class EmptyPaymentsState extends StatelessWidget {
  final VoidCallback onRecordPayment;

  const EmptyPaymentsState({
    Key? key,
    required this.onRecordPayment,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: 'No Payments Yet',
      message: 'Record your first payment to track revenue and manage outstanding invoices.',
      icon: Icons.payments,
      actionButton: ElevatedButton.icon(
        onPressed: onRecordPayment,
        icon: Icon(Icons.add_chart),
        label: Text('Record Payment'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }
}

// Error state
class ErrorState extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback onRetry;
  final IconData icon;

  const ErrorState({
    Key? key,
    required this.title,
    required this.message,
    required this.onRetry,
    this.icon = Icons.error_outline,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: title,
      message: message,
      icon: icon,
      iconColor: Theme.of(context).colorScheme.error,
      actionButton: OutlinedButton.icon(
        onPressed: onRetry,
        icon: Icon(Icons.refresh),
        label: Text('Try Again'),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Theme.of(context).colorScheme.error),
        ),
      ),
    );
  }
}

// Network error state
class NetworkErrorState extends StatelessWidget {
  final VoidCallback onRetry;

  const NetworkErrorState({
    Key? key,
    required this.onRetry,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ErrorState(
      title: 'Connection Error',
      message: 'Unable to connect to the server. Please check your internet connection and try again.',
      onRetry: onRetry,
      icon: Icons.wifi_off,
    );
  }
}

// Permission error state
class PermissionErrorState extends StatelessWidget {
  final VoidCallback onRequestPermission;

  const PermissionErrorState({
    Key? key,
    required this.onRequestPermission,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ErrorState(
      title: 'Permission Required',
      message: 'This feature requires additional permissions to work properly.',
      onRetry: onRequestPermission,
      icon: Icons.lock_outline,
    );
  }
}