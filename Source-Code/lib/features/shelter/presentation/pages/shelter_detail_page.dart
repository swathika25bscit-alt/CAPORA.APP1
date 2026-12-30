import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/shelter.dart';
import '../providers/shelter_provider.dart';
import '../../../booking/presentation/pages/booking_page.dart';

class ShelterDetailPage extends StatelessWidget {
  final Shelter shelter;
  const ShelterDetailPage({super.key, required this.shelter});

  @override
  Widget build(BuildContext context) {
    final current = context.watch<ShelterProvider>().shelters.firstWhere(
          (s) => s.id == shelter.id, orElse: () => shelter);
    final color = current.status == 'Open' ? AppColors.success : current.status == 'Full' ? AppColors.error : Colors.grey;
    return Scaffold(
      appBar: AppBar(title: Text(current.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Shelter Status', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      Chip(label: Text(current.status, style: const TextStyle(color: Colors.white)), backgroundColor: color),
                    ],
                  ),
                  const Divider(height: 24),
                  _InfoRow(Icons.location_on_outlined, '${current.address}, ${current.district}'),
                  _InfoRow(Icons.people_outline, '${current.occupied} occupied of ${current.capacity}'),
                  _InfoRow(Icons.bedroom_outlined, '${current.available} spaces available'),
                  _InfoRow(Icons.my_location, '${current.latitude.toStringAsFixed(4)}, ${current.longitude.toStringAsFixed(4)}'),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(value: (current.occupancyRate / 100).clamp(0.0, 1.0).toDouble(), minHeight: 10,
                      backgroundColor: Colors.grey.shade200, valueColor: AlwaysStoppedAnimation(color)),
                  const SizedBox(height: 6),
                  Text('${current.occupancyRate.toStringAsFixed(1)}% capacity used', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  if (current.resources.isNotEmpty) ...[
                    const Divider(height: 24),
                    const Text('Available Resources', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, children: current.resources.map((r) => Chip(label: Text(r))).toList()),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: current.status == 'Open'
                ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookingPage(shelter: current)))
                : null,
            icon: const Icon(Icons.assignment_ind),
            label: const Text('Allocate Space / Register Family'),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoRow(this.icon, this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ]),
      );
}
