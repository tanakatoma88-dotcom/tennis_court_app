// lib/screens/venue_capture_screen.dart
import 'package:flutter/material.dart';
import 'package:tennis_court_app/services/database_service.dart';
import '../models/court_model.dart';

class VenueCaptureScreen extends StatefulWidget {
  const VenueCaptureScreen({super.key});
  @override
  _VenueCaptureScreenState createState() => _VenueCaptureScreenState();
}

class _VenueCaptureScreenState extends State<VenueCaptureScreen> {
  final _formKey = GlobalKey<FormState>();
  final _courtNameController = TextEditingController();
  final _venueNameController = TextEditingController();
  late Future<List<Court>> _courtsFuture;

  @override
  void initState() {
    super.initState();
    _refreshCourtList();
  }

  void _refreshCourtList() {
    setState(() {
      _courtsFuture = DatabaseService.getCourts();
    });
  }

  void _addCourt() async {
    if (_formKey.currentState!.validate()) {
      final court = Court(name: _courtNameController.text, venue: _venueNameController.text);
      await DatabaseService.addCourt(court);
      _courtNameController.clear();
      _venueNameController.clear();
      _refreshCourtList();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Court Added'), backgroundColor: Colors.green),
      );
    }
  }

  // --- NEW: Method to show the update dialog ---
  void _showUpdateCourtDialog(Court court) {
    final courtNameUpdateController = TextEditingController(text: court.name);
    final venueNameUpdateController = TextEditingController(text: court.venue);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Update Court'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: courtNameUpdateController,
                decoration: const InputDecoration(labelText: 'Court Name'),
              ),
              TextField(
                controller: venueNameUpdateController,
                decoration: const InputDecoration(labelText: 'Venue Name'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final updatedCourt = Court(
                  id: court.id,
                  name: courtNameUpdateController.text,
                  venue: venueNameUpdateController.text,
                );
                await DatabaseService.updateCourt(updatedCourt);
                _refreshCourtList();
                Navigator.pop(context);
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );
  }

  // --- NEW: Method to show the delete confirmation ---
  void _confirmDeleteCourt(Court court) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Confirm Delete'),
          content: Text('Are you sure you want to delete ${court.name}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                await DatabaseService.deleteCourt(court.id!);
                _refreshCourtList();
                Navigator.pop(context);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Capture Court & Venue'),
        backgroundColor: Colors.black.withOpacity(0.3),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(image: AssetImage("assets/images/back11.jpg"), fit: BoxFit.cover),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(color: Colors.black.withOpacity(0.5), borderRadius: BorderRadius.circular(16.0)),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _courtNameController,
                        style: const TextStyle(color: Colors.white),
                        decoration: _buildInputDecoration('Court Name (e.g., Center Court)'),
                        validator: (value) => value!.isEmpty ? 'Enter a court name' : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _venueNameController,
                        style: const TextStyle(color: Colors.white),
                        decoration: _buildInputDecoration('Venue Name (e.g., Tennis Arena)'),
                        validator: (value) => value!.isEmpty ? 'Enter a venue name' : null,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: _addCourt,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Court'),
                        style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.green.withOpacity(0.7),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Available Courts', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              const Divider(color: Colors.white54),
              Expanded(
                child: FutureBuilder<List<Court>>(
                  future: _courtsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: Colors.white));
                    }
                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(child: Text('No courts added yet.', style: TextStyle(color: Colors.white70)));
                    }
                    final courts = snapshot.data!;
                    return Container(
                      decoration: BoxDecoration(color: Colors.black.withOpacity(0.3), borderRadius: BorderRadius.circular(12)),
                      child: ListView.builder(
                        itemCount: courts.length,
                        itemBuilder: (context, index) {
                          final court = courts[index];
                          return ListTile(
                            leading: const Icon(Icons.sports_tennis, color: Colors.greenAccent),
                            title: Text(court.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            subtitle: Text(court.venue, style: const TextStyle(color: Colors.white70)),
                            // --- NEW: Trailing icons for Update and Delete ---
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blueAccent),
                                  onPressed: () => _showUpdateCourtDialog(court),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                                  onPressed: () => _confirmDeleteCourt(court),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String label) {
    return InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withOpacity(0.5))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.greenAccent)));
  }
}
