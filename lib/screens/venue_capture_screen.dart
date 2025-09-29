import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class VenueCaptureScreen extends StatefulWidget {
  const VenueCaptureScreen({super.key});

  @override
  State<VenueCaptureScreen> createState() => _VenueCaptureScreenState();
}

class _VenueCaptureScreenState extends State<VenueCaptureScreen> {
  final _courtNumberController = TextEditingController();
  final _venueNameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  Future<void> _saveVenue() async {
    if (_formKey.currentState!.validate()) {
      await StorageService.saveCourtNumber(_courtNumberController.text);
      await StorageService.saveVenueName(_venueNameController.text);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Venue saved successfully')),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Capture Venue Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              TextFormField(
                controller: _courtNumberController,
                decoration: const InputDecoration(
                  labelText: 'Court Number',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.numbers),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter court number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _venueNameController,
                decoration: const InputDecoration(
                  labelText: 'Venue Name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_city),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter venue name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveVenue,
                  child: const Text(
                    'Save',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _courtNumberController.dispose();
    _venueNameController.dispose();
    super.dispose();
  }
}
