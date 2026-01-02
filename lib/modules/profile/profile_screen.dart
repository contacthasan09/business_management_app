// lib/modules/profile/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';

class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            // Profile Picture
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.blue.withOpacity(0.1),
              ),
              child: userProvider.userPhoto != null
                  ? CircleAvatar(
                      backgroundImage: NetworkImage(userProvider.userPhoto!),
                      radius: 60,
                    )
                  : Icon(
                      Icons.person,
                      size: 60,
                      color: Colors.blue,
                    ),
            ),
            
            SizedBox(height: 20),
            
            // User Info
            Card(
              child: ListTile(
                leading: Icon(Icons.person, color: Colors.blue),
                title: Text('Name'),
                subtitle: Text(userProvider.userName),
                trailing: Icon(Icons.edit),
                onTap: () => _editName(context, userProvider),
              ),
            ),
            
            Card(
              child: ListTile(
                leading: Icon(Icons.email, color: Colors.green),
                title: Text('Email'),
                subtitle: Text(userProvider.userEmail),
              ),
            ),
            
            if (userProvider.userPhone != null)
              Card(
                child: ListTile(
                  leading: Icon(Icons.phone, color: Colors.orange),
                  title: Text('Phone'),
                  subtitle: Text(userProvider.userPhone!),
                  trailing: Icon(Icons.edit),
                  onTap: () => _editPhone(context, userProvider),
                ),
              ),
            
            SizedBox(height: 30),
            
            // Actions
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await userProvider.signOut();
                  Navigator.of(context).pushReplacementNamed('/login');
                },
                icon: Icon(Icons.logout),
                label: Text('Sign Out'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  void _editName(BuildContext context, UserProvider userProvider) {
    final controller = TextEditingController(text: userProvider.userName);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Name'),
        content: TextFormField(
          controller: controller,
          decoration: InputDecoration(labelText: 'Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                await userProvider.updateProfile(name: controller.text);
                Navigator.pop(context);
              }
            },
            child: Text('Save'),
          ),
        ],
      ),
    );
  }
  
  void _editPhone(BuildContext context, UserProvider userProvider) {
    final controller = TextEditingController(text: userProvider.userPhone ?? '');
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Phone'),
        content: TextFormField(
          controller: controller,
          decoration: InputDecoration(labelText: 'Phone Number'),
          keyboardType: TextInputType.phone,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await userProvider.updateProfile(phone: controller.text);
              Navigator.pop(context);
            },
            child: Text('Save'),
          ),
        ],
      ),
    );
  }
}