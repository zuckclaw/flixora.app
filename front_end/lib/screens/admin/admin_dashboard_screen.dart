import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../../services/api_service.dart';
import 'admin_movies_screen.dart';
import 'admin_orders_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      drawer: _buildDrawer(context),
      appBar: AppBar(
        title: Text('ADMIN DASHBOARD'),
        backgroundColor: AppColors.primaryDark,
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              await ApiService.logout();
              Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome, Administrator',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Manage your cinema operations',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            SizedBox(height: 30),
            
            // Stats Row
            Row(
              children: [
                _buildStatCard(
                  'Movies',
                  'Manage catalog',
                  Icons.movie,
                  AppColors.primaryBlue,
                  () => Navigator.push(context, MaterialPageRoute(builder: (context) => AdminMoviesScreen())),
                ),
                SizedBox(width: 16),
                _buildStatCard(
                  'Orders',
                  'View history',
                  Icons.assignment,
                  AppColors.accentCyan,
                  () => Navigator.push(context, MaterialPageRoute(builder: (context) => AdminOrdersScreen())),
                ),
              ],
            ),
            
            SizedBox(height: 40),
            
            Text(
              'Quick Actions',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20),
            
            _buildActionItem(
              context,
              'Add New Movie',
              'Quickly add a movie to the catalog',
              Icons.add_to_photos,
              () {
                // Navigate to edit movie screen in "add" mode
              },
            ),
            _buildActionItem(
              context,
              'Cinema Settings',
              'Manage theaters and seats',
              Icons.settings_input_component,
              () {},
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 30),
              ),
              SizedBox(height: 20),
              Text(
                title,
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionItem(BuildContext context, String title, String subtitle, IconData icon, VoidCallback onTap) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      child: ListTile(
        onTap: onTap,
        tileColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.bgCardLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(title, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        trailing: Icon(Icons.arrow_forward_ios, color: AppColors.textSecondary, size: 16),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.bgDark,
      child: ListView(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(gradient: AppColors.primaryGradient),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(Icons.admin_panel_settings, color: Colors.white, size: 50),
                Text('Flixora Admin', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          ListTile(
            leading: Icon(Icons.dashboard, color: Colors.white),
            title: Text('Dashboard', style: TextStyle(color: Colors.white)),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: Icon(Icons.movie, color: Colors.white),
            title: Text('Manage Movies', style: TextStyle(color: Colors.white)),
            onTap: () {
               Navigator.pop(context);
               Navigator.push(context, MaterialPageRoute(builder: (context) => AdminMoviesScreen()));
            },
          ),
          ListTile(
            leading: Icon(Icons.assignment, color: Colors.white),
            title: Text('Global Orders', style: TextStyle(color: Colors.white)),
            onTap: () {
               Navigator.pop(context);
               Navigator.push(context, MaterialPageRoute(builder: (context) => AdminOrdersScreen()));
            },
          ),
          Divider(color: Colors.white10),
          ListTile(
            leading: Icon(Icons.logout, color: Colors.redAccent),
            title: Text('Sign Out', style: TextStyle(color: Colors.redAccent)),
            onTap: () async {
              await ApiService.logout();
              Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
            },
          ),
        ],
      ),
    );
  }
}
