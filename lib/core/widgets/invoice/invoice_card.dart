// lib/core/widgets/invoice/invoice_card.dart
import 'package:flutter/material.dart';
import '../../../core/models/invoice.dart';
import '../../../core/utils/formatters.dart';
import 'status_chip.dart';

class InvoiceCard extends StatelessWidget {
  final Invoice invoice;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool showClientInfo;
  final bool showActions;

  const InvoiceCard({
    Key? key,
    required this.invoice,
    required this.onTap,
    this.onLongPress,
    this.showClientInfo = true,
    this.showActions = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          invoice.invoiceNumber,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          Formatters.formatDate(invoice.issueDate),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.hintColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusChip(status: invoice.status),
                ],
              ),
              
              SizedBox(height: 12),
              
              // Client Info (if enabled)
              if (showClientInfo && invoice.client.name.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      invoice.client.name,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (invoice.client.company != null)
                      Text(
                        invoice.client.company!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.hintColor,
                        ),
                      ),
                  ],
                ),
              
              SizedBox(height: 12),
              
              // Amount and Due Date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Amount',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.hintColor,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        Formatters.formatCurrency(invoice.total),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                  
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Due Date',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.hintColor,
                        ),
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            invoice.isOverdue ? Icons.warning : Icons.calendar_today,
                            size: 16,
                            color: invoice.isOverdue 
                                ? Colors.red 
                                : theme.hintColor,
                          ),
                          SizedBox(width: 4),
                          Text(
                            Formatters.formatDate(invoice.dueDate),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: invoice.isOverdue 
                                  ? Colors.red 
                                  : theme.textTheme.bodyMedium?.color,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              
              SizedBox(height: 8),
              
              // Payment Status
              if (invoice.balanceDue > 0)
                Column(
                  children: [
                    Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Balance Due',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          Formatters.formatCurrency(invoice.balanceDue),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                    
                    // Progress bar for partial payments
                    if (invoice.paidAmount > 0)
                      Column(
                        children: [
                          SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: invoice.paidAmount / invoice.total,
                            backgroundColor: theme.dividerColor,
                            color: Colors.green,
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(3),
                          ),
                          SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Paid: ${Formatters.formatCurrency(invoice.paidAmount)}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.green,
                                ),
                              ),
                              Text(
                                '${((invoice.paidAmount / invoice.total) * 100).toStringAsFixed(0)}%',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.hintColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                  ],
                ),
              
              // Actions (if enabled)
              if (showActions)
                Column(
                  children: [
                    Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildActionButton(
                          icon: Icons.visibility,
                          label: 'View',
                          onTap: onTap,
                          theme: theme,
                        ),
                        _buildActionButton(
                          icon: Icons.edit,
                          label: 'Edit',
                          onTap: () {}, // Implement edit
                          theme: theme,
                        ),
                        _buildActionButton(
                          icon: Icons.share,
                          label: 'Share',
                          onTap: () {}, // Implement share
                          theme: theme,
                        ),
                        _buildActionButton(
                          icon: Icons.payment,
                          label: 'Pay',
                          onTap: () {}, // Implement payment
                          theme: theme,
                          color: theme.primaryColor,
                        ),
                      ],
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required ThemeData theme,
    Color? color,
  }) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: color ?? theme.hintColor,
                ),
                SizedBox(height: 4),
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: color ?? theme.hintColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Invoice Card with thumbnail
class InvoiceCardWithThumbnail extends StatelessWidget {
  final Invoice invoice;
  final VoidCallback onTap;
  final Widget? thumbnail;

  const InvoiceCardWithThumbnail({
    Key? key,
    required this.invoice,
    required this.onTap,
    this.thumbnail,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Row(
          children: [
            // Thumbnail
            Container(
              width: 80,
              height: 100,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
              child: thumbnail ??
                  Icon(
                    Icons.receipt,
                    size: 32,
                    color: Theme.of(context).primaryColor,
                  ),
            ),
            
            // Content
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          invoice.invoiceNumber,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        StatusChip(status: invoice.status),
                      ],
                    ),
                    
                    SizedBox(height: 8),
                    
                    Text(
                      invoice.client.name,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    
                    SizedBox(height: 8),
                    
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Amount',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context).hintColor,
                                  ),
                            ),
                            Text(
                              Formatters.formatCurrency(invoice.total),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: Theme.of(context).primaryColor,
                                  ),
                            ),
                          ],
                        ),
                        
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Due Date',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context).hintColor,
                                  ),
                            ),
                            Text(
                              Formatters.formatDate(invoice.dueDate),
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Invoice Card Grid Item
class InvoiceGridItem extends StatelessWidget {
  final Invoice invoice;
  final VoidCallback onTap;

  const InvoiceGridItem({
    Key? key,
    required this.invoice,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status Badge
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: invoice.statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  invoice.formattedStatus,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: invoice.statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              
              SizedBox(height: 12),
              
              // Invoice Number
              Text(
                invoice.invoiceNumber,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              
              SizedBox(height: 4),
              
              // Client Name
              Text(
                invoice.client.name,
                style: Theme.of(context).textTheme.bodyMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              
              Spacer(),
              
              // Amount and Date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    Formatters.formatCurrency(invoice.total),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).primaryColor,
                        ),
                  ),
                  
                  Text(
                    Formatters.formatDate(invoice.issueDate),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).hintColor,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}