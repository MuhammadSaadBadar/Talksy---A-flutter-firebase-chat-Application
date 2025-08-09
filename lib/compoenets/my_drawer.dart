import 'package:talksy/services/auth/auth_sevice.dart';
import 'package:talksy/pages/my_settings.dart';
import 'package:flutter/material.dart';

class MyDrawer extends StatelessWidget {
  const MyDrawer({super.key});

  // 🧨 Delete Account Function
  void delFunction(BuildContext context) async {
    final _auth = AuthService();
    final passwordController = TextEditingController();

    // 1. First confirmation dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
            width: 1,
          ),
        ),
        title: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Theme.of(context).colorScheme.error,
              size: 24,
            ),
            const SizedBox(width: 12),
            Text(
              "Confirm Delete",
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
        content: Text(
          "Are you sure you want to delete your account? This action cannot be undone.",
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.onSurface,
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            child: const Text("Cancel"),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    // 2. Password input dialog
    final password = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("Verify Your Identity"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Please enter your password to confirm deletion:"),
            const SizedBox(height: 16),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Password',
                hintText: 'Enter your password',
                prefixIcon: const Icon(Icons.lock_outline),
                border: const OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.primary,
                    width: 2,
                  ),
                ),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.onSurface,
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            child: const Text("Cancel"),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: () {
              if (passwordController.text.isNotEmpty) {
                Navigator.pop(context, passwordController.text);
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            child: const Text("Confirm"),
          ),
        ],
      ),
    );

    if (password == null || password.isEmpty) return;

    // 3. Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // 4. Attempt account deletion
      await _auth.deleteAccount(password);

      // 5. Success flow
      Navigator.of(context).pop(); // Close loading
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account deleted successfully')),
      );

      // Navigate to auth screen
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      Navigator.of(context).pop(); // Close loading
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  // 🚪 Logout Function
  void logoutFunction(BuildContext context) {
    final _auth = AuthService();
    _auth.signOut();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Logged out successfully')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Drawer(
      backgroundColor: colorScheme.background,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            children: [
              //-----------------------------
              // LOGO
              //-----------------------------
              DrawerHeader(
                child: Center(
                  child: Icon(
                    Icons.message,
                    size: 60,
                    color: colorScheme.primary,
                  ),
                ),
              ),

              //-----------------------------
              // Home
              //-----------------------------
              Padding(
                padding: const EdgeInsets.only(left: 20),
                child: ListTile(
                  leading: Icon(Icons.home, color: colorScheme.primary),
                  title: Text(
                    'H O M E',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                  },
                ),
              ),

              //-----------------------------
              // Settings
              //-----------------------------
              Padding(
                padding: const EdgeInsets.only(left: 20),
                child: ListTile(
                  leading: Icon(Icons.settings, color: colorScheme.primary),
                  title: Text(
                    'S E T T I N G S',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => MySettings()),
                    );
                  },
                ),
              ),
            ],
          ),

          //-----------------------------
          // Footer with Delete and Logout
          //-----------------------------
          Column(
            children: [
              //-----------------------------
              // Delete Account
              //-----------------------------
              Padding(
                padding: const EdgeInsets.only(left: 20, bottom: 20),
                child: ListTile(
                  leading: Icon(Icons.delete, color: Colors.white),
                  title: Text(
                    'D E L E T E A C C O U N T',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () async => delFunction(context),
                ),
              ),

              //-----------------------------
              // Logout
              //-----------------------------
              Padding(
                padding: const EdgeInsets.only(left: 20, bottom: 20),
                child: ListTile(
                  leading: Icon(Icons.logout, color: colorScheme.primary),
                  title: Text(
                    'L O G O U T',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    final _auth = AuthService();
                    _auth.signOut();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Logged out successfully')),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
