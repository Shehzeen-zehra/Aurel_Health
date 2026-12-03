import 'package:flutter/material.dart';

class InvestigationsScreen extends StatelessWidget {
  const InvestigationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Investigations')),
      body: const Center(
        child: Text(
          'No investigations added yet.',
          style: TextStyle(fontSize: 16),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // We will add the investigation form here.
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
