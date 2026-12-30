import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/shelter.dart';

class ShelterCard extends StatelessWidget {
  final Shelter shelter;
  final VoidCallback onTap;
  const ShelterCard({super.key, required this.shelter, required this.onTap});

  Color get _statusColor => switch (shelter.status) {
        'Open' => AppColors.success,
        'Full' => AppColors.error,
        _ => Colors.grey,
      };

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(shelter.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                  Chip(
                    label: Text(shelter.status, style: const TextStyle(color: Colors.white, fontSize: 11)),
                    backgroundColor: _statusColor,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text('${shelter.address}, ${shelter.district}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: (shelter.occupancyRate / 100).clamp(0.0, 1.0).toDouble(),
                  minHeight: 8,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(_statusColor),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${shelter.occupied} / ${shelter.capacity} occupied', style: const TextStyle(fontSize: 12)),
                  Text('${shelter.available} free', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _statusColor)),
                ],
              ),
              if (shelter.resources.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  children: shelter.resources.map((r) => Chip(
                    label: Text(r, style: const TextStyle(fontSize: 11)),
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  )).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
