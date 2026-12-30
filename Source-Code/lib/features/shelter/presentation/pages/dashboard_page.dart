import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../admin/presentation/pages/admin_panel_page.dart';
import '../../../alerts/presentation/pages/alerts_page.dart';
import '../../../alerts/presentation/providers/alert_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../resources/presentation/providers/resource_provider.dart';
import '../../../safety/presentation/pages/safety_page.dart';
import '../providers/shelter_provider.dart';
import 'shelter_detail_page.dart';
import 'shelter_map_page.dart';
import '../widgets/dashboard_widgets.dart';

class DashboardPage extends StatelessWidget {
  final ApiClient? api;
  const DashboardPage({super.key, this.api});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShelterProvider>();
    final alerts = context.watch<AlertProvider>();
    final resources = context.watch<ResourceProvider>();
    final isCoordinator = context.watch<AuthProvider>().isCoordinator;
    final open = provider.shelters.where((s) => s.status == 'Open').length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryDark]),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Emergency Response Overview',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 6),
                    Text('Real-time shelter capacity, alerts & resource status',
                        style: TextStyle(color: Colors.white70, fontSize: 13)),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AlertsPage())),
                icon: Badge(
                  label: Text('${alerts.alerts.length}'),
                  child: const Icon(Icons.notifications_active, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (alerts.alerts.isNotEmpty)
          Card(
            color: AppColors.error.withOpacity(0.08),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: AppColors.error.withOpacity(0.35)),
            ),
            child: ListTile(
              leading: const Icon(Icons.warning_amber_rounded, color: AppColors.error),
              title: Text(alerts.alerts.first.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: Text('${alerts.alerts.first.severity} • ${alerts.alerts.first.district}', style: const TextStyle(fontSize: 12)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AlertsPage())),
            ),
          ),
        const SizedBox(height: 14),
        if (provider.loading)
          const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
        else if (provider.error != null)
          _ErrorBanner(message: provider.error!)
        else ...[
          ShelterSummary(
            totalCapacity: provider.totalCapacity,
            totalOccupied: provider.totalOccupied,
            totalAvailable: provider.totalAvailable,
            openCount: open,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Card(
                  child: ListTile(
                    leading: const Icon(Icons.inventory, color: AppColors.secondary),
                    title: Text('${resources.totalUnits}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    subtitle: Text('Supply Units (${resources.lowStockCount} low)', style: const TextStyle(fontSize: 12)),
                  ),
                ),
              ),
              Expanded(
                child: Card(
                  child: ListTile(
                    leading: const Icon(Icons.campaign, color: AppColors.accent),
                    title: Text('${alerts.alerts.length}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    subtitle: Text('${alerts.criticalCount} Critical Alerts', style: const TextStyle(fontSize: 12)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ActionChip(
                avatar: const Icon(Icons.map, size: 18, color: AppColors.primary),
                label: const Text('Shelter Map'),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ShelterMapPage())),
              ),
              ActionChip(
                avatar: const Icon(Icons.notifications, size: 18, color: AppColors.error),
                label: const Text('Alerts'),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AlertsPage())),
              ),
              ActionChip(
                avatar: const Icon(Icons.health_and_safety, size: 18, color: AppColors.success),
                label: const Text('Safety & Response'),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SafetyPage())),
              ),
              if (isCoordinator && api != null)
                ActionChip(
                  avatar: const Icon(Icons.admin_panel_settings, size: 18, color: AppColors.secondary),
                  label: const Text('Admin Panel'),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminPanelPage(api: api!))),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Shelters', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              TextButton(
                onPressed: () => context.read<ShelterProvider>().setOnlyOpen(!provider.onlyOpen),
                child: Text(provider.onlyOpen ? 'Show All' : 'Open Only'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ShelterList(
            shelters: provider.filtered.take(3).toList(),
            onTap: (s) => Navigator.push(context, MaterialPageRoute(builder: (_) => ShelterDetailPage(shelter: s))),
          ),
        ],
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});
  @override
  Widget build(BuildContext context) => Card(
        color: AppColors.error.withOpacity(0.1),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Backend unavailable, showing cached data.\n$message', style: const TextStyle(color: AppColors.error)),
        ),
      );
}
