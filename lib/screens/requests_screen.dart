import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models.dart';
import '../state/app_state.dart';

class RequestsScreen extends StatelessWidget {
  const RequestsScreen({super.key});

  Color _statusColor(String status) {
    switch (status) {
      case 'Accepted':
        return Colors.green.shade700;
      case 'Rejected':
        return Colors.red.shade700;
      default:
        return Colors.orange.shade800;
    }
  }

  void _showArrangeSessionDialog(
      BuildContext context,
      AppState appState,
      SkillRequest request,
      ) {
    final dateTimeController = TextEditingController();
    final locationController = TextEditingController();
    String mode = 'Online';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Arrange Session: ${request.skillTitle}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: mode,
                  decoration: const InputDecoration(labelText: 'Session Mode'),
                  items: ['Online', 'Face-to-Face']
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setDialogState(() => mode = val);
                    }
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: dateTimeController,
                  decoration: const InputDecoration(
                    labelText: 'Date & Time (e.g. Tomorrow, 4:00 PM)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: locationController,
                  decoration: InputDecoration(
                    labelText: mode == 'Online'
                        ? 'Meeting Link (e.g. Google Meet / Zoom)'
                        : 'Meeting Place (e.g. Campus Library)',
                  ),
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
                if (dateTimeController.text.trim().isEmpty ||
                    locationController.text.trim().isEmpty) {
                  return;
                }
                appState.saveSession(
                  request: request,
                  mode: mode,
                  dateTimeText: dateTimeController.text,
                  linkOrLocation: locationController.text,
                );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Session arranged! Check the Sessions tab.'),
                  ),
                );
              },
              child: const Text('Save Session'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final requests = appState.requests;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Learning Requests'),
      ),
      body: requests.isEmpty
          ? const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'No learning requests yet.\nGo to Skills and tap "Request to Learn" on any skill.',
            textAlign: TextAlign.center,
          ),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: requests.length,
        itemBuilder: (context, index) {
          final SkillRequest req = requests[index];
          final statusColor = _statusColor(req.status);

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
                          req.skillTitle,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Chip(
                        label: Text(
                          req.status,
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('Learner: ${req.learnerName}'),
                  Text('Skill Provider: ${req.providerName}'),
                  const SizedBox(height: 10),
                  if (req.status == 'Pending')
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: () => appState.updateRequestStatus(
                            req.id,
                            'Rejected',
                          ),
                          child: const Text('Reject'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () => appState.updateRequestStatus(
                            req.id,
                            'Accepted',
                          ),
                          child: const Text('Accept'),
                        ),
                      ],
                    )
                  else if (req.status == 'Accepted')
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton.icon(
                        onPressed: () => _showArrangeSessionDialog(
                          context,
                          appState,
                          req,
                        ),
                        icon: const Icon(Icons.event),
                        label: const Text('Arrange Session'),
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