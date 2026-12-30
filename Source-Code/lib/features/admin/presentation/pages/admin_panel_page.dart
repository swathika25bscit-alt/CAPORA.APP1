import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../alerts/domain/entities/emergency_alert.dart';
import '../../../alerts/presentation/providers/alert_provider.dart';
import '../../../auth/domain/entities/user.dart';
import '../../../resources/presentation/providers/resource_provider.dart';
import '../../../shelter/presentation/pages/add_shelter_page.dart';
import '../../../shelter/presentation/providers/shelter_provider.dart';

class AdminPanelPage extends StatefulWidget {
  final ApiClient api;
  const AdminPanelPage({super.key, required this.api});

  @override
  State<AdminPanelPage> createState() => _AdminPanelPageState();
}

class _AdminPanelPageState extends State<AdminPanelPage> {
  List<User> _users = [];
  bool _loadingUsers = false;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _loadingUsers = true);
    try {
      final data = await widget.api.get('/users');
      _users = (data as List).map((e) => User.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      _users = const [
        User(id: 'USR-001', name: 'CAPORA Coordinator', role: 'Coordinator', email: 'admin@capora.org', phone: '+94-11-2691111'),
        User(id: 'USR-002', name: 'Field Responder', role: 'Responder', email: 'responder@capora.org', phone: '+94-11-2692222'),
      ];
    } finally {
      if (mounted) setState(() => _loadingUsers = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shelters = context.watch<ShelterProvider>();
    final resources = context.watch<ResourceProvider>();
    final alerts = context.watch<AlertProvider>();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Coordinator Admin Panel'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'Shelters & Cap'),
              Tab(text: 'Announcements'),
              Tab(text: 'Users'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ElevatedButton.icon(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddShelterPage())),
                  icon: const Icon(Icons.add_location_alt),
                  label: const Text('Register New Shelter'),
                ),
                const SizedBox(height: 12),
                ...shelters.shelters.map((s) => Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(child: Text(s.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
                                Text(s.status, style: TextStyle(color: s.status == 'Open' ? AppColors.success : AppColors.error, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            Text('${s.district} • Occupied ${s.occupied}/${s.capacity} (Avail: ${s.available})'),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: [
                                OutlinedButton(
                                  onPressed: () => shelters.updateOccupancy(s.id, (s.occupied - 10).clamp(0, s.capacity).toInt()),
                                  child: const Text('-10 Occ'),
                                ),
                                OutlinedButton(
                                  onPressed: () => shelters.updateOccupancy(s.id, (s.occupied + 10).clamp(0, s.capacity).toInt()),
                                  child: const Text('+10 Occ'),
                                ),
                                OutlinedButton(
                                  onPressed: () => shelters.toggleActive(s.id, !s.active),
                                  child: Text(s.active ? 'Close Shelter' : 'Reopen'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    )),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Active Alerts: ${alerts.alerts.length}  •  Low-Stock Resources: ${resources.lowStockCount}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ...alerts.alerts.map((a) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.campaign, color: AppColors.primary),
                        title: Text(a.title),
                        subtitle: Text('${a.severity} • ${a.district}\n${a.message}'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: AppColors.error),
                          onPressed: () => alerts.dismiss(a.id),
                        ),
                      ),
                    )),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () async {
                    await alerts.broadcast(const EmergencyAlert(
                      id: '',
                      title: 'Shelter Capacity Sync Notice',
                      message: 'All district coordinators please verify shelter occupancy counts.',
                      severity: 'Advisory',
                      district: 'All Districts',
                      issuedAt: '',
                    ));
                  },
                  icon: const Icon(Icons.send),
                  label: const Text('Send Quick Sync Announcement'),
                ),
              ],
            ),
            _loadingUsers
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _users.length,
                    itemBuilder: (context, i) {
                      final u = _users[i];
                      return Card(
                        child: ListTile(
                          leading: const CircleAvatar(child: Icon(Icons.person)),
                          title: Text(u.name),
                          subtitle: Text('${u.email} • ${u.phone}'),
                          trailing: Chip(label: Text(u.role)),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
