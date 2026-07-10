import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/theme_viewmodel.dart';
import '../../viewmodels/dashboard_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../login/change_password_screen.dart';
import 'shop_profile_screen.dart';
import 'printer_settings_screen.dart';
import '../login/login_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showBackupDialog(BuildContext context, DashboardViewModel dashVM) async {
    final backupData = await dashVM.exportBackup();
    if (backupData == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to generate backup')),
        );
      }
      return;
    }

    final jsonString = jsonEncode(backupData);
    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Database Backup Exported'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Copy this JSON backup script. You can save this text in a secure file and use it to restore your database on any device.',
                style: TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 100,
                child: SingleChildScrollView(
                  child: Text(
                    jsonString,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 10, color: Colors.grey),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.copy),
              label: const Text('Copy to Clipboard'),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: jsonString));
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Backup JSON copied to clipboard'), backgroundColor: Colors.green),
                );
              },
            ),
          ],
        );
      },
    );
  }

  void _showRestoreDialog(BuildContext context, DashboardViewModel dashVM) {
    final textController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Restore Database'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Paste your exported JSON database backup text below:', style: TextStyle(fontSize: 12)),
              const SizedBox(height: 12),
              TextField(
                controller: textController,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Backup JSON Text',
                  hintText: '{"shop": ..., "products": [...], "bills": [...]}',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                final text = textController.text.trim();
                if (text.isEmpty) return;

                try {
                  final decoded = jsonDecode(text) as Map<String, dynamic>;
                  final success = await dashVM.restoreBackup(decoded);
                  
                  if (context.mounted) {
                    Navigator.pop(context);
                    if (success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Database restored successfully!'), backgroundColor: Colors.green),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(dashVM.errorMessage ?? 'Restore failed'), backgroundColor: Colors.red),
                      );
                    }
                  }
                } catch (e) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Invalid backup JSON format'), backgroundColor: Colors.red),
                  );
                }
              },
              child: const Text('Restore DB', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'POS Billing Application',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.point_of_sale_rounded, size: 40, color: Colors.indigo),
      children: [
        const Text('A professional cross-platform Point of Sale (POS) Billing solution. Fits Bluetooth, Wi-Fi, and USB thermal printers.'),
        const SizedBox(height: 12),
        const Text('Developer: Senior POS Solutions Team'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeVM = Provider.of<ThemeViewModel>(context);
    final dashVM = Provider.of<DashboardViewModel>(context);
    final authVM = Provider.of<AuthViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('App Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Section: Store Settings
                _buildSectionHeader('Store Setup'),
                Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.storefront_rounded),
                        title: const Text('Shop Profile'),
                        subtitle: const Text('Manage store name, address, logo, currency'),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ShopProfileScreen())),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.print_outlined),
                        title: const Text('Printer Config'),
                        subtitle: const Text('Configure Bluetooth, WiFi, USB and sizes'),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PrinterSettingsScreen())),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Section: Security
                _buildSectionHeader('System & Security'),
                Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.lock_reset_rounded),
                        title: const Text('Change Password'),
                        subtitle: const Text('Update admin owner passcode'),
                        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ChangePasswordScreen())),
                      ),
                      const Divider(height: 1),
                      // Theme Switch
                      SwitchListTile(
                        secondary: const Icon(Icons.dark_mode_outlined),
                        title: const Text('Dark Theme'),
                        subtitle: const Text('Enable HSL custom dark UI colors'),
                        value: themeVM.isDarkMode,
                        onChanged: (val) => themeVM.toggleTheme(val),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Section: Data Tools
                _buildSectionHeader('Database Utilities'),
                Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.cloud_upload_outlined, color: Colors.blue),
                        title: const Text('Backup Database', style: TextStyle(color: Colors.blue)),
                        subtitle: const Text('Export products and bills history JSON'),
                        onTap: () => _showBackupDialog(context, dashVM),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.settings_backup_restore_rounded, color: Colors.red),
                        title: const Text('Restore Database', style: TextStyle(color: Colors.red)),
                        subtitle: const Text('Wipe current tables and import backup JSON'),
                        onTap: () => _showRestoreDialog(context, dashVM),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Section: About
                _buildSectionHeader('Support'),
                Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.info_outline_rounded),
                        title: const Text('About App'),
                        subtitle: const Text('POS application build information'),
                        onTap: () => _showAboutDialog(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Logout Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: const Text('Sign Out Session'),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Sign Out'),
                          content: const Text('Are you sure you want to end your POS session?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(context);
                                authVM.logout();
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                                );
                              },
                              child: const Text('Logout'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 28.0, top: 8, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
