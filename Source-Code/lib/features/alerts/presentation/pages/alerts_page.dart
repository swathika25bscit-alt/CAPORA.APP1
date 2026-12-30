import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/emergency_alert.dart';
import '../providers/alert_provider.dart';

class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AlertProvider>();
    final isCoordinator = context.watch<AuthProvider>().isCoordinator;

    return Scaffold(
      appBar: AppBar(title: const Text('Emergency Alerts')),
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : provider.alerts.isEmpty
              ? const Center(child: Text('No active emergency alerts'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.alerts.length,
                  itemBuilder: (context, i) {
                    final a = provider.alerts[i];
                    final color = _severityColor(a.severity);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: color.withOpacity(0.45), width: 1.5),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.campaign, color: color),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: color.withOpacity(0.14),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(a.severity.toUpperCase(), style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
                                ),
                                const SizedBox(width: 8),
                                Text(a.district, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                const Spacer(),
                                if (isCoordinator)
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 20),
                                    onPressed: () => provider.dismiss(a.id),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(a.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Text(a.message, style: const TextStyle(height: 1.4)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: isCoordinator
          ? FloatingActionButton.extended(
              onPressed: () => _showBroadcastDialog(context),
              icon: const Icon(Icons.notification_add),
              label: const Text('Broadcast Alert'),
            )
          : null,
    );
  }

  Color _severityColor(String severity) {
    switch (severity) {
      case 'Critical':
        return AppColors.error;
      case 'Warning':
        return AppColors.accent;
      default:
        return AppColors.secondary;
    }
  }

  void _showBroadcastDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final msgCtrl = TextEditingController();
    final districtCtrl = TextEditingController(text: 'All Districts');
    String severity = 'Warning';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Broadcast Emergency Alert'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Alert Title')),
                const SizedBox(height: 10),
                TextField(controller: msgCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Incident Message')),
                const SizedBox(height: 10),
                TextField(controller: districtCtrl, decoration: const InputDecoration(labelText: 'District')),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: severity,
                  decoration: const InputDecoration(labelText: 'Severity'),
                  items: const ['Critical', 'Warning', 'Advisory']
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) => setState(() => severity = v ?? 'Warning'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (titleCtrl.text.trim().isEmpty || msgCtrl.text.trim().isEmpty) return;
                await context.read<AlertProvider>().broadcast(
                      EmergencyAlert(
                        id: '',
                        title: titleCtrl.text.trim(),
                        message: msgCtrl.text.trim(),
                        severity: severity,
                        district: districtCtrl.text.trim(),
                        issuedAt: '',
                      ),
                    );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Send Alert'),
            ),
          ],
        ),
      ),
    );
  }
}
