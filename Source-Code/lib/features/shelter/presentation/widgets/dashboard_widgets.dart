import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../shelter/domain/entities/shelter.dart';
import '../../shelter/presentation/widgets/shelter_card.dart';

class ShelterSummary extends StatelessWidget {
  final int totalCapacity;
  final int totalOccupied;
  final int totalAvailable;
  final int openCount;
  const ShelterSummary({super.key, required this.totalCapacity, required this.totalOccupied, required this.totalAvailable, required this.openCount});

  @override
  Widget build(BuildContext context) {
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.45),
      children: [
        _StatTile('Total Capacity', '$totalCapacity', Icons.warehouse, AppColors.secondary),
        _StatTile('Occupied', '$totalOccupied', Icons.people, AppColors.primary),
        _StatTile('Available', '$totalAvailable', Icons.bedroom_child, AppColors.success),
        _StatTile('Open Shelters', '$openCount', Icons.check_circle_outline, AppColors.accent),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final String title, value;
  final IconData icon;
  final Color color;
  const _StatTile(this.title, this.value, this.icon, this.color);
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              Icon(icon, color: color, size: 20),
            ]),
            Text(value, style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }
}

class ShelterList extends StatelessWidget {
  final List<Shelter> shelters;
  final void Function(Shelter) onTap;
  const ShelterList({super.key, required this.shelters, required this.onTap});

  @override
  Widget build(BuildContext context) {
    if (shelters.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: Text('No shelters match your filters', style: TextStyle(color: Colors.grey))),
      );
    }
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: shelters.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) => ShelterCard(shelter: shelters[i], onTap: () => onTap(shelters[i])),
    );
  }
}
