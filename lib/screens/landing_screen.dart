// lib/screens/landing_screen.dart

import 'package:flutter/material.dart';
import 'package:tennis_court_app/screens/app_settings_screen.dart';
import 'package:tennis_court_app/screens/draw_capture_screen.dart';
import 'package:tennis_court_app/screens/order_of_play_screen.dart';
import 'package:tennis_court_app/screens/tournament_bracket_screen.dart';
import 'package:tennis_court_app/screens/venue_capture_screen.dart';
// 1. IMPORT THE WIDGETS YOU WANT TO ADD
import 'package:tennis_court_app/widgets/upcoming_matches_widget.dart';
import 'package:tennis_court_app/widgets/news_updates_widget.dart';
import 'package:tennis_court_app/widgets/app_drawer.dart';

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Helper function to create consistently styled buttons
    Widget _buildMenuButton({
      required IconData icon,
      required String label,
      required VoidCallback onPressed,
    }) {
      return ElevatedButton.icon(
        icon: Icon(icon, size: 24),
        label: Text(label),
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: Colors.black.withOpacity(0.6),
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.white.withOpacity(0.3)),
          ),
        ),
      );
    }

    return Scaffold(
      drawer: const AppDrawer(), // The drawer is already here
      appBar: AppBar(
        title: const Text('H.M.T.B Main Menu'),
        backgroundColor: Colors.black.withOpacity(0.5),
        elevation: 0,
        // automaticallyImplyLeading is true by default, which is what we want with a drawer
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AppSettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/back11.jpg"), // Consistent background
            fit: BoxFit.cover,
          ),
        ),
        // Use a ListView to allow scrolling through all the content
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
          children: [
            // 2. ADD THE UPCOMING MATCHES WIDGET HERE
            const UpcomingMatchesWidget(),

            const SizedBox(height: 24),

            // 3. ADD THE NEWS WIDGET FOR A COMPLETE DASHBOARD FEEL
            const NewsUpdatesWidget(),

            const SizedBox(height: 32),

            // --- NAVIGATION BUTTONS ---
            const Text(
              'MAIN MENU',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
                letterSpacing: 1.2,
              ),
            ),
            const Divider(color: Colors.white54, height: 20),

            _buildMenuButton(
              icon: Icons.list_alt,
              label: 'View Order of Play',
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const OrderOfPlayScreen()));
              },
            ),
            const SizedBox(height: 16),

            _buildMenuButton(
              icon: Icons.emoji_events,
              label: 'View Tournament Bracket',
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const TournamentBracketScreen()));
              },
            ),
            const SizedBox(height: 32),

            // --- ADMIN SECTION ---
            const Text(
              'ADMINISTRATION',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
                letterSpacing: 1.2,
              ),
            ),
            const Divider(color: Colors.white54, height: 20),

            _buildMenuButton(
              icon: Icons.group_add,
              label: 'Manage Players & Draw',
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const DrawCaptureScreen()));
              },
            ),
            const SizedBox(height: 16),

            _buildMenuButton(
              icon: Icons.sports_tennis,
              label: 'Manage Courts & Venues',
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const VenueCaptureScreen()));
              },
            ),
          ],
        ),
      ),
    );
  }
}
