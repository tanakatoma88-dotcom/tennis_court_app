// File: lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import '../widgets/app_drawer.dart'; // Import the drawer we just created

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 1. Add the AppDrawer to the Scaffold
      drawer: const AppDrawer(),

      // 2. Add an AppBar. The drawer icon will automatically appear.
      appBar: AppBar(
        title: const Text('Home'),
        backgroundColor: Colors.green, // Match the drawer header color
      ),
      body: const Center(
        child: Text(
          'Welcome to the Tennis Court App!',
          style: TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
