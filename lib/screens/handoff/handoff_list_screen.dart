import 'package:flutter/material.dart';

import '../../database/database_helper.dart';
import '../../models/handoff.dart';
import 'handoff_preview_screen.dart';

class HandoffListScreen extends StatefulWidget {
  const HandoffListScreen({super.key});

  @override
  State<HandoffListScreen> createState() => _HandoffListScreenState();
}

class _HandoffListScreenState extends State<HandoffListScreen> {
  late Future<List<Map<String, dynamic>>> _handoffsFuture;

  @override
  void initState() {
    super.initState();
    _loadHandoffs();
  }

  void _loadHandoffs() {
    _handoffsFuture = DatabaseHelper.instance.getHandoffs();
  }

  String _formatDate(String date) {
    final parsedDate = DateTime.tryParse(date);

    if (parsedDate == null) return date;

    return '${parsedDate.day}/${parsedDate.month}/${parsedDate.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Medical Handoffs')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _handoffsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load handoffs.'));
          }

          final handoffMaps = snapshot.data ?? [];

          if (handoffMaps.isEmpty) {
            return const Center(child: Text('No medical handoffs saved yet.'));
          }

          final handoffs = handoffMaps
              .map((map) => Handoff.fromMap(map))
              .toList();

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: handoffs.length,
            itemBuilder: (context, index) {
              final handoff = handoffs[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            HandoffPreviewScreen(handoff: handoff),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          handoff.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Created: ${_formatDate(handoff.createdDate)}',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          handoff.summary,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (handoff.additionalNotes.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Additional notes: ${handoff.additionalNotes}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
