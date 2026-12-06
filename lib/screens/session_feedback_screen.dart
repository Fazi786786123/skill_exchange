import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models.dart';
import '../state/app_state.dart';

class SessionFeedbackScreen extends StatelessWidget {
  const SessionFeedbackScreen({super.key});

  void _showFeedbackDialog(
      BuildContext context,
      AppState appState,
      SessionInfo session,
      ) {
    int selectedRating = session.rating ?? 5;
    final commentController =
    TextEditingController(text: session.feedbackComment ?? '');

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Feedback: ${session.skillTitle}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Rating (1 to 5):'),
                const SizedBox(height: 6),
                DropdownButtonFormField<int>(
                  initialValue: selectedRating,
                  decoration: const InputDecoration(labelText: 'Stars'),
                  items: [1, 2, 3, 4, 5]
                      .map(
                        (r) => DropdownMenuItem<int>(
                      value: r,
                      child: Text('$r / 5'),
                    ),
                  )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => selectedRating = val);
                    }
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: commentController,
                  decoration: const InputDecoration(
                    labelText: 'Short Feedback Comment',
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                appState.addFeedback(
                  session.id,
                  selectedRating,
                  commentController.text,
                );
                Navigator.pop(ctx);
              },
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final sessions = appState.sessions;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sessions & Feedback'),
      ),
      body: sessions.isEmpty
          ? const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'No sessions arranged yet.\nAccept a request in Requests and tap "Arrange Session".',
            textAlign: TextAlign.center,
          ),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: sessions.length,
        itemBuilder: (context, index) {
          final SessionInfo session = sessions[index];
          final hasFeedback = session.rating != null;

          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          session.skillTitle,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Chip(
                        label: Text(session.mode),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('Time: ${session.dateTimeText}'),
                  Text(
                    session.mode == 'Online'
                        ? 'Link: ${session.linkOrLocation}'
                        : 'Location: ${session.linkOrLocation}',
                  ),
                  const Divider(height: 18),
                  if (hasFeedback) ...[
                    Text(
                      'Rating: ${session.rating} / 5',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    if ((session.feedbackComment ?? '').isNotEmpty)
                      Text('Comment: ${session.feedbackComment}'),
                    const SizedBox(height: 6),
                  ] else
                    const Text(
                      'No feedback submitted yet.',
                      style: TextStyle(fontStyle: FontStyle.italic),
                    ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton(
                      onPressed: () =>
                          _showFeedbackDialog(context, appState, session),
                      child: Text(
                        hasFeedback ? 'Edit Feedback' : 'Leave Feedback',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}