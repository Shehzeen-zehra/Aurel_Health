import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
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
        padding: const EdgeInsets.all(AppTheme.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                radius: 35,
                backgroundColor: AppTheme.lavender,
                child: const Icon(
                  Icons.medical_information_outlined,
                  size: 38,
                  color: AppTheme.primaryColor,
                ),
              ),
            ),

            const SizedBox(height: 20),

            Center(
              child: Text(
                handoff.title,
                textAlign: TextAlign.center,
                style: AppTheme.textTheme.headlineSmall,
              ),
            ),

            const SizedBox(height: 8),

            Center(
              child: Text(
                'Created on ${_formatDate(handoff.createdDate)}',
                style: AppTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.mutedText,
                ),
              ),
            ),

            const SizedBox(height: 32),

            Text('Medical Summary', style: AppTheme.textTheme.titleLarge),

            const SizedBox(height: 12),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.lavender,
                borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              ),
              child: Text(
                handoff.summary,
                style: AppTheme.textTheme.bodyLarge?.copyWith(
                  height: 1.6,
                  color: AppTheme.textColor,
                ),
              ),
            ),

            const SizedBox(height: 28),

            Text('Additional Notes', style: AppTheme.textTheme.titleLarge),

            const SizedBox(height: 12),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.white,
                borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                border: Border.all(color: AppTheme.lavender),
                boxShadow: AppTheme.softShadow,
              ),
              child: Text(
                handoff.additionalNotes.isEmpty
                    ? 'No additional notes provided.'
                    : handoff.additionalNotes,
                style: AppTheme.textTheme.bodyLarge?.copyWith(
                  height: 1.6,
                  color: handoff.additionalNotes.isEmpty
                      ? AppTheme.mutedText
                      : AppTheme.textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
