import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/shelter_provider.dart';
import '../widgets/dashboard_widgets.dart';
import 'shelter_detail_page.dart';
import 'shelter_map_page.dart';

class SheltersPage extends StatelessWidget {
  const SheltersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShelterProvider>();
    final districts = ['All', ...{for (final s in provider.shelters) s.district}];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: provider.setQuery,
                  decoration: const InputDecoration(
                    hintText: 'Search by name, district or address',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Interactive Map',
                icon: const Icon(Icons.map_outlined),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ShelterMapPage()),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: districts.map((d) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(d),
                        selected: provider.query == d || (d == 'All' && provider.query.isEmpty),
                        onSelected: (_) => provider.setQuery(d == 'All' ? '' : d),
                      ),
                    )).toList(),
                  ),
                ),
              ),
              FilterChip(
                label: const Text('Open'),
                selected: provider.onlyOpen,
                onSelected: provider.setOnlyOpen,
              ),
              const SizedBox(width: 4),
              PopupMenuButton<ShelterSort>(
                icon: const Icon(Icons.sort),
                tooltip: 'Sort Shelters',
                onSelected: provider.setSort,
                itemBuilder: (_) => const [
                  PopupMenuItem(value: ShelterSort.mostAvailable, child: Text('Most Available')),
                  PopupMenuItem(value: ShelterSort.lowestOccupancy, child: Text('Lowest Occupancy %')),
                  PopupMenuItem(value: ShelterSort.nameAsc, child: Text('Name (A-Z)')),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (provider.loading) const Center(child: CircularProgressIndicator())
              else ShelterList(
                shelters: provider.filtered,
                onTap: (s) => Navigator.push(context, MaterialPageRoute(builder: (_) => ShelterDetailPage(shelter: s))),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
