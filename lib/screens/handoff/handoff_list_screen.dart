import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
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
            return Center(
              child: Text(
                'Unable to load handoffs.',
                style: AppTheme.textTheme.bodyLarge?.copyWith(
                  color: AppTheme.alertText,
                ),
              ),
            );
          }

          final handoffMaps = snapshot.data ?? [];

          if (handoffMaps.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.folder_open_outlined,
                      size: 55,
                      color: AppTheme.primaryLight,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No medical handoffs saved yet.',
                      style: AppTheme.textTheme.bodyLarge?.copyWith(
                        color: AppTheme.mutedText,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          final handoffs = handoffMaps
              .map((map) => Handoff.fromMap(map))
              .toList();

          return ListView.builder(
            padding: const EdgeInsets.all(AppTheme.screenPadding),
            itemCount: handoffs.length,
            itemBuilder: (context, index) {
              final handoff = handoffs[index];

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                  side: const BorderSide(color: AppTheme.lavender),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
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
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: AppTheme.lavender,
                              child: const Icon(
                                Icons.medical_information_outlined,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                handoff.title,
                                style: AppTheme.textTheme.titleMedium,
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: AppTheme.primaryLight,
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        Text(
                          'Created: ${_formatDate(handoff.createdDate)}',
                          style: AppTheme.textTheme.bodySmall?.copyWith(
                            color: AppTheme.mutedText,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          handoff.summary,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.textTheme.bodyMedium,
                        ),

                        if (handoff.additionalNotes.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Additional Notes: ${handoff.additionalNotes}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.textTheme.bodySmall?.copyWith(
                              color: AppTheme.mutedText,
                            ),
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
