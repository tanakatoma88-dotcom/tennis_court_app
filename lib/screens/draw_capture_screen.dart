import 'package:flutter/material.dart';
import '../models/player.dart';
import '../widgets/player_tile.dart';

class DrawCaptureScreen extends StatefulWidget {
  const DrawCaptureScreen({super.key});

  @override
  State<DrawCaptureScreen> createState() => _DrawCaptureScreenState();
}

class _DrawCaptureScreenState extends State<DrawCaptureScreen> {
  final _playerNameController = TextEditingController();
  final List<Player> _players = [];

  void _addPlayer() {
    if (_playerNameController.text.isNotEmpty && _players.length < 32) {
      setState(() {
        _players.add(
          Player(
            seed: _players.length + 1,
            name: _playerNameController.text,
          ),
        );
        _playerNameController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Player added (${_players.length}/32)'),
          duration: const Duration(seconds: 1),
        ),
      );
    } else if (_players.length >= 32) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maximum 32 players reached')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Capture Draw - Round of 32'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _playerNameController,
                    decoration: const InputDecoration(
                      labelText: 'Player Name',
                      border: OutlineInputBorder(),
                      hintText: 'Enter player name',
                    ),
                    onSubmitted: (_) => _addPlayer(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _addPlayer,
                  child: const Text('Add'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'Players: ${_players.length}/32',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _players.isEmpty
                ? const Center(
              child: Text('No players added yet'),
            )
                : ListView.builder(
              itemCount: _players.length,
              itemBuilder: (context, index) {
                return PlayerTile(player: _players[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _playerNameController.dispose();
    super.dispose();
  }
}
