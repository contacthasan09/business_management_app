// lib/core/widgets/invoice/status_chip.dart
import 'package:flutter/material.dart';
import '../../../core/models/invoice.dart';
import '../../../core/utils/formatters.dart';

class StatusChip extends StatelessWidget {
  final InvoiceStatus status;
  final bool small;
  final bool outlined;

  const StatusChip({
    Key? key,
    required this.status,
    this.small = false,
    this.outlined = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final statusInfo = _getStatusInfo(status);
    
    if (small) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: outlined ? Colors.transparent : statusInfo.color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(4),
          border: outlined
              ? Border.all(color: statusInfo.color, width: 1)
              : null,
        ),
        child: Text(
          statusInfo.label.substring(0, 1),
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: statusInfo.color,
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: outlined ? Colors.transparent : statusInfo.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: outlined
            ? Border.all(color: statusInfo.color, width: 1)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (statusInfo.icon != null) ...[
            Icon(
              statusInfo.icon,
              size: 14,
              color: statusInfo.color,
            ),
            SizedBox(width: 4),
          ],
          Text(
            statusInfo.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: statusInfo.color,
            ),
          ),
        ],
      ),
    );
  }

  StatusInfo _getStatusInfo(InvoiceStatus status) {
    switch (status) {
      case InvoiceStatus.draft:
        return StatusInfo(
          label: 'Draft',
          color: Colors.grey,
          icon: Icons.edit,
        );
      case InvoiceStatus.sent:
        return StatusInfo(
          label: 'Sent',
          color: Colors.blue,
          icon: Icons.send,
        );
      case InvoiceStatus.paid:
        return StatusInfo(
          label: 'Paid',
          color: Colors.green,
          icon: Icons.check_circle,
        );
      case InvoiceStatus.overdue:
        return StatusInfo(
          label: 'Overdue',
          color: Colors.red,
          icon: Icons.warning,
        );
      case InvoiceStatus.cancelled:
        return StatusInfo(
          label: 'Cancelled',
          color: Colors.orange,
          icon: Icons.cancel,
        );
    }
  }
}

class StatusInfo {
  final String label;
  final Color color;
  final IconData? icon;

  StatusInfo({
    required this.label,
    required this.color,
    this.icon,
  });
}

// Payment Status Chip
class PaymentStatusChip extends StatelessWidget {
  final bool isPaid;
  final double paidAmount;
  final double totalAmount;

  const PaymentStatusChip({
    Key? key,
    required this.isPaid,
    required this.paidAmount,
    required this.totalAmount,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (isPaid) {
      return StatusChip(status: InvoiceStatus.paid);
    }

    if (paidAmount > 0) {
      // Partial payment
      final percentage = (paidAmount / totalAmount * 100).toInt();
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.orange.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.payments, size: 14, color: Colors.orange),
            SizedBox(width: 4),
            Text(
              '\$% Paid',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.orange,
              ),
            ),
          ],
        ),
      );
    }

    // Unpaid
    return StatusChip(status: InvoiceStatus.sent);
  }
}

// Due Date Chip
class DueDateChip extends StatelessWidget {
  final DateTime dueDate;
  final bool isPaid;

  const DueDateChip({
    Key? key,
    required this.dueDate,
    required this.isPaid,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isOverdue = dueDate.isBefore(now) && !isPaid;
    final daysUntilDue = dueDate.difference(now).inDays;

    Color color;
    IconData icon;
    String label;

    if (isPaid) {
      color = Colors.green;
      icon = Icons.check_circle;
      label = 'Paid';
    } else if (isOverdue) {
      color = Colors.red;
      icon = Icons.warning;
      final daysOverdue = now.difference(dueDate).inDays;
      label = '${daysOverdue}d overdue';
    } else if (daysUntilDue == 0) {
      color = Colors.orange;
      icon = Icons.today;
      label = 'Due Today';
    } else if (daysUntilDue <= 7) {
      color = Colors.orange;
      icon = Icons.watch_later;
      label = 'Due in ${daysUntilDue}d';
    } else {
      color = Colors.blue;
      icon = Icons.calendar_today;
      label = 'Due ${Formatters.formatDate(dueDate)}';
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// Invoice Status Filter Chips
class StatusFilterChips extends StatefulWidget {
  final ValueChanged<InvoiceStatus?> onStatusChanged;
  final InvoiceStatus? selectedStatus;

  const StatusFilterChips({
    Key? key,
    required this.onStatusChanged,
    this.selectedStatus,
  }) : super(key: key);

  @override
  _StatusFilterChipsState createState() => _StatusFilterChipsState();
}

class _StatusFilterChipsState extends State<StatusFilterChips> {
  InvoiceStatus? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.selectedStatus;
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        // All chip
        ChoiceChip(
          label: Text('All'),
          selected: _selectedStatus == null,
          onSelected: (_) {
            setState(() {
              _selectedStatus = null;
            });
            widget.onStatusChanged(null);
          },
        ),
        
        // Status chips
        ...InvoiceStatus.values.map((status) {
          final info = _getStatusInfo(status);
          return ChoiceChip(
            label: Text(info.label),
            selectedColor: info.color.withOpacity(0.2),
            labelStyle: TextStyle(
              color: _selectedStatus == status ? info.color : null,
              fontWeight: FontWeight.w500,
            ),
            selected: _selectedStatus == status,
            onSelected: (_) {
              setState(() {
                _selectedStatus = status;
              });
              widget.onStatusChanged(status);
            },
          );
        }).toList(),
      ],
    );
  }

  StatusInfo _getStatusInfo(InvoiceStatus status) {
    switch (status) {
      case InvoiceStatus.draft:
        return StatusInfo(label: 'Draft', color: Colors.grey);
      case InvoiceStatus.sent:
        return StatusInfo(label: 'Sent', color: Colors.blue);
      case InvoiceStatus.paid:
        return StatusInfo(label: 'Paid', color: Colors.green);
      case InvoiceStatus.overdue:
        return StatusInfo(label: 'Overdue', color: Colors.red);
      case InvoiceStatus.cancelled:
        return StatusInfo(label: 'Cancelled', color: Colors.orange);
    }
  }
}