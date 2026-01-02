// lib/core/services/notification_service.dart
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../models/invoice.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle notification tap
      },
    );
  }

  static Future<void> schedulePaymentReminder(Invoice invoice) async {
    if (invoice.isPaid || invoice.status == InvoiceStatus.cancelled) return;

    final dueDate = invoice.dueDate;
    final reminderDate = dueDate.subtract(Duration(days: 3));

    // Schedule reminder 3 days before due date
    await _scheduleNotification(
      id: invoice.id.hashCode,
      title: 'Payment Reminder',
      body: 'Invoice ${invoice.invoiceNumber} is due on ${invoice.dueDate.toLocal().toString().split(' ')[0]}',
      scheduledDate: reminderDate,
    );

    // Schedule overdue notification on due date
    await _scheduleNotification(
      id: invoice.id.hashCode + 1,
      title: 'Invoice Overdue',
      body: 'Invoice ${invoice.invoiceNumber} is now overdue',
      scheduledDate: dueDate.add(Duration(days: 1)),
    );
  }

  static Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    final tz.TZDateTime scheduledTZ = tz.TZDateTime.from(
      scheduledDate,
      tz.local,
    );

    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      scheduledTZ,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'payment_reminders',
          'Payment Reminders',
          channelDescription: 'Reminders for invoice payments',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
     // androidAllowWhileIdle: true,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle, // <-- required now

    //  uiLocalNotificationDateInterpretation:  UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> showPaymentReceivedNotification({
    required String invoiceNumber,
    required double amount,
  }) async {
    await _notificationsPlugin.show(
      0,
      'Payment Received',
      'Payment of \$${amount.toStringAsFixed(2)} received for invoice $invoiceNumber',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'payment_received',
          'Payment Received',
          channelDescription: 'Notifications for received payments',
          importance: Importance.high,
          priority: Priority.high,
          colorized: true,
          color: Colors.green,
        ),
      ),
    );
  }

  static Future<void> showInvoiceSentNotification(String invoiceNumber) async {
    await _notificationsPlugin.show(
      1,
      'Invoice Sent',
      'Invoice $invoiceNumber has been sent to client',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'invoice_sent',
          'Invoice Sent',
          channelDescription: 'Notifications for sent invoices',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
    );
  }

  static Future<void> showOverdueInvoiceNotification(List<Invoice> overdueInvoices) async {
    if (overdueInvoices.isEmpty) return;

    final count = overdueInvoices.length;
    final totalAmount = overdueInvoices.fold(0.0, (sum, invoice) => sum + invoice.balanceDue);

    await _notificationsPlugin.show(
      2,
      'Overdue Invoices',
      '$count invoice(s) overdue. Total: \$${totalAmount.toStringAsFixed(2)}',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'overdue_invoices',
          'Overdue Invoices',
          channelDescription: 'Daily summary of overdue invoices',
          importance: Importance.high,
          priority: Priority.high,
          colorized: true,
          color: Colors.red,
        ),
      ),
    );
  }

  static Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
  }

  static Future<void> cancelNotification(int id) async {
    await _notificationsPlugin.cancel(id);
  }

  static Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notificationsPlugin.pendingNotificationRequests();
  }

  // Daily summary notification
  static Future<void> scheduleDailySummary() async {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1, 9, 0); // 9 AM tomorrow

    await _scheduleNotification(
      id: 9999,
      title: 'Daily Summary',
      body: 'Check your invoice dashboard for today\'s updates',
      scheduledDate: tomorrow,
    );
  }
}