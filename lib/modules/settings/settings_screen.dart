// lib/modules/settings/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:invoice_pro_plus/providers/user_provider.dart';
import 'package:provider/provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../core/widgets/common/custom_appbar.dart';

class SettingsScreen extends StatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _biometricAuth = false;
  bool _autoBackup = true;
  String _currency = 'USD';
  String _language = 'English';
  String _taxRate = '0.0';

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
  
  // Get user details from UserProvider
  final userName = userProvider.userName;
  final userEmail = userProvider.userEmail;
  final userPhone = userProvider.userPhone ?? 'Not specified';
  final userCompany = userProvider.userCompany ?? userName;
  final userAddress = userProvider.userAddress ?? 'Address not specified';
  final userTaxId = userProvider.userData['taxId'] ?? 'N/A';
    
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Settings',
        showBackButton: true,
      ),
      body: ListView(
        children: [
          // Profile Section
          _buildSection(
            title: 'Profile',
            children: [
              ListTile(
                leading: CircleAvatar(
                  child: Icon(Icons.person),
                ),
                title: Text(userEmail),
                subtitle: Text(userEmail),
                trailing: Icon(Icons.edit),
                onTap: () {
                  // Edit profile
                  Navigator.pushNamed(context, '/profile');
                },
              ),
            ],
          ),
          
          // App Settings
          _buildSection(
            title: 'App Settings',
            children: [
              SwitchListTile(
                title: Text('Dark Mode'),
                subtitle: Text('Enable dark theme'),
                value: themeProvider.isDarkMode,
                onChanged: (value) {
                  themeProvider.setDarkMode(value);
                },
              ),
              ListTile(
                leading: Icon(Icons.language),
                title: Text('Language'),
                subtitle: Text(_language),
                trailing: Icon(Icons.chevron_right),
                onTap: () {
                  _showLanguagePicker();
                },
              ),
              ListTile(
                leading: Icon(Icons.attach_money),
                title: Text('Currency'),
                subtitle: Text(_currency),
                trailing: Icon(Icons.chevron_right),
                onTap: () {
                  _showCurrencyPicker();
                },
              ),
              ListTile(
                leading: Icon(Icons.percent),
                title: Text('Default Tax Rate'),
                subtitle: Text('$_taxRate%'),
                trailing: Icon(Icons.chevron_right),
                onTap: () {
                  _showTaxRatePicker();
                },
              ),
            ],
          ),
          
          // Security
          _buildSection(
            title: 'Security',
            children: [
              SwitchListTile(
                title: Text('Biometric Authentication'),
                subtitle: Text('Use fingerprint or face ID'),
                value: _biometricAuth,
                onChanged: (value) {
                  setState(() {
                    _biometricAuth = value;
                  });
                },
              ),
              ListTile(
                leading: Icon(Icons.lock),
                title: Text('Change Password'),
                trailing: Icon(Icons.chevron_right),
                onTap: () {
                  // Change password
                },
              ),
            ],
          ),
          
          // Notifications
          _buildSection(
            title: 'Notifications',
            children: [
              SwitchListTile(
                title: Text('Enable Notifications'),
                subtitle: Text('Receive payment reminders and updates'),
                value: _notificationsEnabled,
                onChanged: (value) {
                  setState(() {
                    _notificationsEnabled = value;
                  });
                },
              ),
              ListTile(
                leading: Icon(Icons.notifications_active),
                title: Text('Notification Settings'),
                subtitle: Text('Customize notification preferences'),
                trailing: Icon(Icons.chevron_right),
                enabled: _notificationsEnabled,
                onTap: () {
                  // Notification settings
                },
              ),
            ],
          ),
          
          // Data Management
          _buildSection(
            title: 'Data Management',
            children: [
              SwitchListTile(
                title: Text('Auto Backup'),
                subtitle: Text('Automatically backup data to cloud'),
                value: _autoBackup,
                onChanged: (value) {
                  setState(() {
                    _autoBackup = value;
                  });
                },
              ),
              ListTile(
                leading: Icon(Icons.backup),
                title: Text('Backup Now'),
                subtitle: Text('Last backup: 2 hours ago'),
                trailing: Icon(Icons.chevron_right),
                onTap: () {
                  // Backup data
                },
              ),
              ListTile(
                leading: Icon(Icons.restore),
                title: Text('Restore Data'),
                trailing: Icon(Icons.chevron_right),
                onTap: () {
                  // Restore data
                },
              ),
              ListTile(
                leading: Icon(Icons.delete),
                title: Text('Clear Cache'),
                subtitle: Text('Free up storage space'),
                trailing: Icon(Icons.chevron_right),
                onTap: () {
                  _showClearCacheDialog();
                },
              ),
            ],
          ),
          
          // About
          _buildSection(
            title: 'About',
            children: [
              ListTile(
                leading: Icon(Icons.info),
                title: Text('About Invoice Pro+'),
                subtitle: Text('Version 1.0.0'),
                trailing: Icon(Icons.chevron_right),
                onTap: () {
                  // Show about dialog
                },
              ),
              ListTile(
                leading: Icon(Icons.star),
                title: Text('Rate App'),
                trailing: Icon(Icons.chevron_right),
                onTap: () {
                  // Rate app
                },
              ),
              ListTile(
                leading: Icon(Icons.share),
                title: Text('Share App'),
                trailing: Icon(Icons.chevron_right),
                onTap: () {
                  // Share app
                },
              ),
              ListTile(
                leading: Icon(Icons.help),
                title: Text('Help & Support'),
                trailing: Icon(Icons.chevron_right),
                onTap: () {
                  // Help & support
                },
              ),
              ListTile(
                leading: Icon(Icons.privacy_tip),
                title: Text('Privacy Policy'),
                trailing: Icon(Icons.chevron_right),
                onTap: () {
                  // Privacy policy
                },
              ),
              ListTile(
                leading: Icon(Icons.description),
                title: Text('Terms of Service'),
                trailing: Icon(Icons.chevron_right),
                onTap: () {
                  // Terms of service
                },
              ),
            ],
          ),
          
          // Logout
          Padding(
            padding: EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: () {
                _showLogoutDialog();
              },
              icon: Icon(Icons.logout),
              label: Text('Log Out'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).hintColor,
              letterSpacing: 1,
            ),
          ),
        ),
        Card(
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  void _showLanguagePicker() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Select Language'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text('English'),
                trailing: _language == 'English' ? Icon(Icons.check) : null,
                onTap: () {
                  setState(() {
                    _language = 'English';
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: Text('Spanish'),
                trailing: _language == 'Spanish' ? Icon(Icons.check) : null,
                onTap: () {
                  setState(() {
                    _language = 'Spanish';
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: Text('French'),
                trailing: _language == 'French' ? Icon(Icons.check) : null,
                onTap: () {
                  setState(() {
                    _language = 'French';
                  });
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCurrencyPicker() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Select Currency'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text('USD - US Dollar'),
                trailing: _currency == 'USD' ? Icon(Icons.check) : null,
                onTap: () {
                  setState(() {
                    _currency = 'USD';
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: Text('EUR - Euro'),
                trailing: _currency == 'EUR' ? Icon(Icons.check) : null,
                onTap: () {
                  setState(() {
                    _currency = 'EUR';
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: Text('GBP - British Pound'),
                trailing: _currency == 'GBP' ? Icon(Icons.check) : null,
                onTap: () {
                  setState(() {
                    _currency = 'GBP';
                  });
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showTaxRatePicker() {
    showDialog(
      context: context,
      builder: (context) {
        final TextEditingController controller = TextEditingController(
          text: _taxRate,
        );
        
        return AlertDialog(
          title: Text('Set Default Tax Rate'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Tax Rate (%)',
              suffixText: '%',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _taxRate = controller.text;
                });
                Navigator.pop(context);
              },
              child: Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showClearCacheDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear Cache'),
        content: Text('This will clear all cached data. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // Clear cache
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Cache cleared successfully'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: Text(
              'Clear',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Log Out'),
        content: Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // Logout logic
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/login');
            },
            child: Text(
              'Log Out',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}