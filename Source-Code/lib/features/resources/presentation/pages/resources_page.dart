import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../shelter/presentation/providers/shelter_provider.dart';
import '../../domain/entities/resource_item.dart';
import '../providers/resource_provider.dart';

class ResourcesPage extends StatelessWidget {
  const ResourcesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ResourceProvider>();
    final categories = const ['All', 'Water', 'Food', 'Medicine', 'Supplies'];

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: categories.map((cat) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: provider.category == cat,
                      onSelected: (_) => provider.setCategory(cat),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: provider.loading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.filtered.length,
                    itemBuilder: (context, i) {
                      final r = provider.filtered[i];
                      final statusColor = r.stockStatus == 'Adequate'
                          ? AppColors.success
                          : (r.stockStatus == 'Low' ? AppColors.accent : AppColors.error);
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: statusColor.withOpacity(0.15),
                                child: Icon(_iconForCategory(r.category), color: statusColor),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(r.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                    Text('${r.shelterName} • ${r.category}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: statusColor.withOpacity(0.12),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(r.stockStatus, style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.w600)),
                                        ),
                                        const SizedBox(width: 8),
                                        Text('${r.quantity} ${r.unit}', style: const TextStyle(fontWeight: FontWeight.w600)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: () => provider.adjustQuantity(r.id, r.quantity - 10),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add_circle_outline, color: AppColors.success),
                                onPressed: () => provider.adjustQuantity(r.id, r.quantity + 10),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Supply'),
      ),
    );
  }

  IconData _iconForCategory(String cat) {
    switch (cat.toLowerCase()) {
      case 'water':
        return Icons.water_drop;
      case 'food':
        return Icons.restaurant;
      case 'medicine':
        return Icons.medical_services;
      default:
        return Icons.inventory_2;
    }
  }

  void _showAddDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '50');
    final unitCtrl = TextEditingController(text: 'units');
    String category = 'Water';
    final shelters = context.read<ShelterProvider>().shelters;
    String shelterId = shelters.isNotEmpty ? shelters.first.id : 'SH-001';
    String shelterName = shelters.isNotEmpty ? shelters.first.name : 'Central Relief Camp';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Emergency Resource'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Item Name')),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: const ['Water', 'Food', 'Medicine', 'Supplies']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => category = v ?? 'Water'),
                ),
                const SizedBox(height: 10),
                if (shelters.isNotEmpty)
                  DropdownButtonFormField<String>(
                    value: shelterId,
                    decoration: const InputDecoration(labelText: 'Shelter'),
                    items: shelters
                        .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name)))
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      final s = shelters.firstWhere((e) => e.id == v);
                      setState(() {
                        shelterId = s.id;
                        shelterName = s.name;
                      });
                    },
                  ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: qtyCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Quantity'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(controller: unitCtrl, decoration: const InputDecoration(labelText: 'Unit')),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                await context.read<ResourceProvider>().addResource(
                      ResourceItem(
                        id: '',
                        shelterId: shelterId,
                        shelterName: shelterName,
                        category: category,
                        name: nameCtrl.text.trim(),
                        quantity: int.tryParse(qtyCtrl.text) ?? 50,
                        unit: unitCtrl.text.trim().isEmpty ? 'units' : unitCtrl.text.trim(),
                      ),
                    );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
