import 'package:flutter/material.dart';

import '../../models/handoff.dart';

class HandoffPreviewScreen extends StatelessWidget {
  final Handoff handoff;

  const HandoffPreviewScreen({super.key, required this.handoff});

  String _formatDate(String date) {
    final parsedDate = DateTime.tryParse(date);

    if (parsedDate == null) return date;

    return '${parsedDate.day}/${parsedDate.month}/${parsedDate.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Handoff Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.medical_information_outlined,
              size: 45,
              color: Color(0xFF245B4A),
            ),

            const SizedBox(height: 20),

            Text(
              handoff.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(
              'Created on ${_formatDate(handoff.createdDate)}',
              style: TextStyle(color: Colors.grey[600]),
            ),

            const SizedBox(height: 28),

            const Text(
              'Medical Summary',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFDCEBE3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                handoff.summary,
                style: const TextStyle(fontSize: 15, height: 1.6),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Additional Notes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F9F7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFDCEBE3)),
              ),
              child: Text(
                handoff.additionalNotes.isEmpty
                    ? 'No additional notes provided.'
                    : handoff.additionalNotes,
                style: const TextStyle(fontSize: 15, height: 1.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
