import 'package:blurrycontainer/blurrycontainer.dart';
import 'package:flutter/material.dart';
import 'package:tennis_court_app/screens/login_screen.dart';
import 'package:tennis_court_app/screens/app_settings_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    // We use BlurryContainer as the root of the Drawer for the frosted glass effect
    return BlurryContainer(
      blur: 5, // The amount of blur
      color: Colors.black.withOpacity(0.3), // The semi-transparent color overlay
      elevation: 0,
      // We clip the container to have rounded corners on the right side
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 0.75, // Drawer takes 75% of screen width
          child: Drawer(
            backgroundColor: Colors.transparent, // Make the default Drawer color transparent
            elevation: 0,
            child: Column(
              children: [
                _buildDrawerHeader(context),
                _buildDrawerMenuList(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the header section of the drawer.
  Widget _buildDrawerHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
      decoration: BoxDecoration(
        image: DecorationImage(
          image: const AssetImage("assets/images/back10.jpg"), // <-- USE YOUR IMAGE HERE
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.5), BlendMode.darken),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // App Logo
          Image.asset(
            'assets/images/hmtb12.png', // Your app logo
            height: 90,
          ),
          const SizedBox(height: 12),
          // App Title
          const Text(
            'H.M.T.B',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            'Tennis Court Manager',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the list of menu items.
  Widget _buildDrawerMenuList(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            // Home/Dashboard Item
            _buildMenuItem(
              context: context,
              title: 'Dashboard',
              icon: Icons.dashboard_rounded,
              onTap: () {
                Navigator.pop(context); // Close the drawer
              },
            ),
            const SizedBox(height: 8),

            // Profile Item (Example)
            _buildMenuItem(
              context: context,
              title: 'Profile',
              icon: Icons.person_rounded,
              onTap: () {
                // TODO: Navigate to Profile Screen
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 8),

            // Settings Item (Example)
            _buildMenuItem(
              context: context,
              title: 'Settings',
              icon: Icons.settings_rounded,
              onTap: () {
                // 1. Close the drawer first.
                Navigator.pop(context);

                // 2. Wait for the drawer's closing animation to finish before pushing the new screen.
                Future.delayed(const Duration(milliseconds: 250), () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const AppSettingsScreen()),
                  );
                });
              },
            ),

            // --- FIX: The extra brace and parenthesis were removed from here ---

            const Spacer(), // Pushes the logout button to the bottom

            // Logout Item
            _buildMenuItem(
              context: context,
              title: 'Logout',
              icon: Icons.logout_rounded,
              textColor: Colors.red.shade300, // Make logout visually distinct
              iconColor: Colors.red.shade300,
              onTap: () {
                // Navigate to Login Screen and remove all previous routes
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                      (Route<dynamic> route) => false,
                );
              },
            ),
            const SizedBox(height: 20), // Some padding at the bottom
          ],
        ),
      ),
    );
  }

  /// Helper method to create consistently styled menu items.
  Widget _buildMenuItem({
    required BuildContext context,
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    Color? textColor,
    Color? iconColor,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: iconColor ?? Colors.white.withOpacity(0.8),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: textColor ?? Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      splashColor: Colors.greenAccent.withOpacity(0.3), // Accent color for tap feedback
      onTap: onTap,
    );
  }
}
