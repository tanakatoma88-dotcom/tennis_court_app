// lib/screens/draw_capture_screen.dart
import 'package:flutter/material.dart';
import 'package:tennis_court_app/models/court_model.dart';
import 'package:tennis_court_app/services/database_service.dart';
import '../models/player_model.dart';

class DrawCaptureScreen extends StatefulWidget {
  const DrawCaptureScreen({super.key});
  @override
  State<DrawCaptureScreen> createState() => _DrawCaptureScreenState();
}

class _DrawCaptureScreenState extends State<DrawCaptureScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _seedController = TextEditingController();
  late Future<List<Player>> _playersFuture;

  @override
  void initState() {
    super.initState();
    _refreshPlayerList();
  }

  void _refreshPlayerList() {
    setState(() {
      _playersFuture = DatabaseService.getPlayers();
    });
  }

  void _addPlayer() async {
    if (_formKey.currentState!.validate()) {
      final player = Player(
        name: _nameController.text,
        seed: int.parse(_seedController.text),
      );
      await DatabaseService.addPlayer(player);
      _nameController.clear();
      _seedController.clear();
      _refreshPlayerList();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Player Added'), backgroundColor: Colors.green),
        );
      }
    }
  }

  void _showUpdatePlayerDialog(Player player) {
    final nameUpdateController = TextEditingController(text: player.name);
    final seedUpdateController =
    TextEditingController(text: player.seed.toString());

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Update Player'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameUpdateController,
                decoration: const InputDecoration(labelText: 'Player Name'),
              ),
              TextField(
                controller: seedUpdateController,
                decoration: const InputDecoration(labelText: 'Seed'),
                keyboardType: TextInputType.number,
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
                final updatedPlayer = Player(
                  id: player.id,
                  name: nameUpdateController.text,
                  seed: int.parse(seedUpdateController.text),
                );
                await DatabaseService.updatePlayer(updatedPlayer);
                _refreshPlayerList();
                Navigator.pop(context);
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );
  }

  void _confirmDeletePlayer(Player player) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Confirm Delete'),
          content: Text('Are you sure you want to delete ${player.name}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                await DatabaseService.deletePlayer(player.id!);
                _refreshPlayerList();
                Navigator.pop(context);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  void _generateDraw() async {
    // Show a loading indicator
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) =>
        const Center(child: CircularProgressIndicator()));

    // Get the current list of players and courts from the database
    final List<Player> players = await DatabaseService.getPlayers();
    final List<Court> courts = await DatabaseService.getCourts();

    // Hide loading dialog
    if (!mounted) return;
    Navigator.pop(context);

    // Check if there are enough players and at least one court
    if (players.length < 2 || courts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(courts.isEmpty
            ? 'Cannot generate draw. Please add at least one court in Venue Management.'
            : 'Cannot generate draw. At least 2 players are required.'),
        backgroundColor: Colors.red,
      ));
      return;
    }

    // Call the service with the fetched data
    await DatabaseService.generateAndSaveDraw(players, courts);

    // Show success message
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Draw Generated & Matches Scheduled!'),
          backgroundColor: Colors.blue));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Manage Players & Draw'),
        backgroundColor: Colors.black.withOpacity(0.3),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(
            color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
              image: AssetImage("assets/images/back11.jpg"),
              fit: BoxFit.cover),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(16.0)),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nameController,
                        style: const TextStyle(color: Colors.white),
                        decoration: _buildInputDecoration('Player Name'),
                        validator: (value) =>
                        value!.isEmpty ? 'Enter a name' : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _seedController,
                        style: const TextStyle(color: Colors.white),
                        decoration: _buildInputDecoration('Seed'),
                        keyboardType: TextInputType.number,
                        validator: (value) =>
                        value!.isEmpty ? 'Enter a seed' : null,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: _addPlayer,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Player'),
                        style: ElevatedButton.styleFrom(
                            foregroundColor: Colors.white,
                            backgroundColor: Colors.green.withOpacity(0.7),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12))),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Current Players',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
              const Divider(color: Colors.white54),
              Expanded(
                child: FutureBuilder<List<Player>>(
                  future: _playersFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                          child: CircularProgressIndicator(color: Colors.white));
                    }
                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(
                          child: Text('No players added yet.',
                              style: TextStyle(color: Colors.white70)));
                    }
                    final players = snapshot.data!;
                    return Container(
                      decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(12)),
                      child: ListView.builder(
                        itemCount: players.length,
                        itemBuilder: (context, index) {
                          final player = players[index];
                          return ListTile(
                            leading: CircleAvatar(
                                backgroundColor: Colors.greenAccent,
                                foregroundColor: Colors.black,
                                child: Text(player.seed.toString(),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold))),
                            title: Text(player.name,
                                style: const TextStyle(color: Colors.white)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit,
                                      color: Colors.blueAccent),
                                  onPressed: () => _showUpdatePlayerDialog(player),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.redAccent),
                                  onPressed: () => _confirmDeletePlayer(player),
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
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _generateDraw,
                  icon: const Icon(Icons.shuffle),
                  label: const Text('Shuffle & Create Draw'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    foregroundColor: Colors.white,
                    backgroundColor: Colors.blue.withOpacity(0.8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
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
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.5))),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.greenAccent)));
  }
}
