import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../alerts/presentation/pages/alerts_page.dart';
import '../../../alerts/presentation/providers/alert_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../booking/presentation/pages/booking_page.dart';
import '../../../booking/presentation/pages/bookings_page.dart';
import '../../../booking/presentation/providers/booking_provider.dart';
import '../../../resources/presentation/pages/resources_page.dart';
import '../../../resources/presentation/providers/resource_provider.dart';
import '../../../safety/presentation/pages/safety_page.dart';
import '../providers/shelter_provider.dart';
import 'add_shelter_page.dart';
import 'dashboard_page.dart';
import 'shelters_page.dart';

class HomeShell extends StatefulWidget {
  final ApiClient api;
  const HomeShell({super.key, required this.api});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  Timer? _retryTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncAll());
    _retryTimer = Timer.periodic(const Duration(seconds: 20), (_) async {
      if (!widget.api.isOnline.value) {
        final ok = await widget.api.checkHealth();
        if (ok && mounted) _syncAll();
      }
    });
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    super.dispose();
  }

  Future<void> _syncAll() async {
    await widget.api.checkHealth();
    if (!mounted) return;
    await Future.wait([
      context.read<ShelterProvider>().load(),
      context.read<BookingProvider>().load(),
      context.read<ResourceProvider>().load(),
      context.read<AlertProvider>().load(),
    ]);
  }

  Future<void> _logout() async {
    await context.read<AuthProvider>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(api: widget.api),
      const SheltersPage(),
      const ResourcesPage(),
      const BookingPage(),
      const BookingsPage(),
      ProfilePage(api: widget.api, onLogout: _logout),
    ];

    const destinations = [
      NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Overview'),
      NavigationDestination(icon: Icon(Icons.apartment_outlined), selectedIcon: Icon(Icons.apartment), label: 'Shelters'),
      NavigationDestination(icon: Icon(Icons.inventory_2_outlined), selectedIcon: Icon(Icons.inventory_2), label: 'Resources'),
      NavigationDestination(icon: Icon(Icons.assignment_ind_outlined), selectedIcon: Icon(Icons.assignment_ind), label: 'Allocate'),
      NavigationDestination(icon: Icon(Icons.list_alt_outlined), selectedIcon: Icon(Icons.list_alt), label: 'Bookings'),
      NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 720;
        return Scaffold(
          appBar: AppBar(
            title: const Text('CAPORA'),
            actions: [
              ValueListenableBuilder<bool>(
                valueListenable: widget.api.isOnline,
                builder: (_, online, __) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Chip(
                    visualDensity: VisualDensity.compact,
                    backgroundColor: online ? AppColors.success : AppColors.accent,
                    label: Text(
                      online ? 'Online' : 'Offline',
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.health_and_safety_outlined),
                tooltip: 'Safety & Response',
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SafetyPage())),
              ),
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                tooltip: 'Emergency Alerts',
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AlertsPage())),
              ),
              IconButton(
                icon: const Icon(Icons.add_location_alt),
                tooltip: 'Register Shelter',
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddShelterPage())),
              ),
              IconButton(icon: const Icon(Icons.refresh), onPressed: _syncAll),
            ],
          ),
          body: Column(
            children: [
              ValueListenableBuilder<bool>(
                valueListenable: widget.api.isOnline,
                builder: (_, online, __) {
                  if (online) return const SizedBox.shrink();
                  return MaterialBanner(
                    backgroundColor: AppColors.accent.withOpacity(0.15),
                    leading: const Icon(Icons.cloud_off, color: AppColors.accent),
                    content: const Text('Offline-friendly mode: showing cached shelter data. Auto-retry active.'),
                    actions: [
                      TextButton(onPressed: _syncAll, child: const Text('Retry Now')),
                    ],
                  );
                },
              ),
              Expanded(
                child: Row(
                  children: [
                    if (wide)
                      NavigationRail(
                        selectedIndex: _index,
                        onDestinationSelected: (i) => setState(() => _index = i),
                        labelType: NavigationRailLabelType.all,
                        destinations: destinations
                            .map((d) => NavigationRailDestination(
                                  icon: d.icon,
                                  selectedIcon: d.selectedIcon,
                                  label: Text(d.label),
                                ))
                            .toList(),
                      ),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _syncAll,
                        child: pages[_index],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: _index,
                  onDestinationSelected: (i) => setState(() => _index = i),
                  destinations: destinations,
                ),
        );
      },
    );
  }
}

class ProfilePage extends StatelessWidget {
  final ApiClient api;
  final Future<void> Function() onLogout;
  const ProfilePage({super.key, required this.api, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 36,
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.person, size: 36, color: Colors.white),
                ),
                const SizedBox(height: 12),
                Text(user?.name ?? 'Responder', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text('${user?.role ?? 'Responder'}  •  ${user?.email ?? ''}', style: const TextStyle(color: Colors.grey)),
                if ((user?.phone ?? '').isNotEmpty) Text(user!.phone, style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => _editProfile(context),
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit Profile'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: ListTile(
            leading: const Icon(Icons.dns_outlined, color: AppColors.primary),
            title: const Text('Backend API Endpoint'),
            subtitle: Text(api.baseUrl),
            trailing: TextButton(
              onPressed: () => _editApiUrl(context),
              child: const Text('Change'),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Card(
          child: ListTile(
            leading: Icon(Icons.info_outline, color: AppColors.primary),
            title: Text('CAPORA v1.0.0'),
            subtitle: Text('Emergency Shelter Management System\nFlutter + C++ Clean Architecture'),
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: onLogout,
          icon: const Icon(Icons.logout),
          label: const Text('Sign Out'),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
        ),
      ],
    );
  }

  void _editProfile(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final nameCtrl = TextEditingController(text: auth.user?.name ?? '');
    final phoneCtrl = TextEditingController(text: auth.user?.phone ?? '');
    String role = auth.user?.role ?? 'Responder';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Update Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Full Name')),
            const SizedBox(height: 10),
            TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Phone')),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: ['Responder', 'Coordinator', 'Citizen'].contains(role) ? role : 'Responder',
              decoration: const InputDecoration(labelText: 'Role'),
              items: const ['Responder', 'Coordinator', 'Citizen']
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
              onChanged: (v) => role = v ?? role,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              await auth.updateProfile(name: nameCtrl.text, phone: phoneCtrl.text, role: role);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _editApiUrl(BuildContext context) {
    final urlCtrl = TextEditingController(text: api.baseUrl);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Backend Server URL'),
        content: TextField(
          controller: urlCtrl,
          decoration: const InputDecoration(
            labelText: 'URL (Emulator: 10.0.2.2:8080, LAN: 192.168.x.x:8080)',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final nextUrl = urlCtrl.text.trim();
              if (nextUrl.isNotEmpty) {
                api.baseUrl = nextUrl;
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString('capora_api_url', nextUrl);
                await api.checkHealth();
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
