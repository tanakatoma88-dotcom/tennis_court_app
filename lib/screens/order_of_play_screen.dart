import 'package:flutter/material.dart';
import '../models/match.dart';
import '../widgets/match_card.dart';

class OrderOfPlayScreen extends StatefulWidget {
  const OrderOfPlayScreen({super.key});

  @override
  State<OrderOfPlayScreen> createState() => _OrderOfPlayScreenState();
}

class _OrderOfPlayScreenState extends State<OrderOfPlayScreen> {
  final List<Match> _matches = [
    Match(
      court: 'Court 1',
      time: '10:00 AM',
      players: 'Player A vs Player B',
      round: 'Round of 32',
    ),
    Match(
      court: 'Court 2',
      time: '10:30 AM',
      players: 'Player C vs Player D',
      round: 'Round of 32',
    ),
    Match(
      court: 'Court 1',
      time: '12:00 PM',
      players: 'Player E vs Player F',
      round: 'Round of 32',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Order of Play'),
      ),
      body: _matches.isEmpty
          ? const Center(
        child: Text('No matches scheduled'),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _matches.length,
        itemBuilder: (context, index) {
          return MatchCard(match: _matches[index]);
        },
      ),
    );
  }
}
