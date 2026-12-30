import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/safety_models.dart';

class SafetyPage extends StatelessWidget {
  const SafetyPage({super.key});

  static const List<SafetyGuideline> _guidelines = [
    SafetyGuideline(
      id: 'GL-001',
      title: 'Flood Evacuation Safety',
      category: 'Flood',
      steps: [
        'Move immediately to higher ground or an open CAPORA shelter.',
        'Avoid walking or driving through moving floodwater.',
        'Disconnect main electrical breakers before leaving home.',
        'Carry drinking water, medicines, and waterproof ID documents.',
      ],
    ),
    SafetyGuideline(
      id: 'GL-002',
      title: 'Earthquake Drop, Cover & Hold',
      category: 'Earthquake',
      steps: [
        'Drop onto your hands and knees to prevent falling.',
        'Cover your head and neck under a sturdy table or against an interior wall.',
        'Hold on until shaking stops completely before evacuating.',
        'Use stairs instead of elevators and watch for aftershocks.',
      ],
    ),
    SafetyGuideline(
      id: 'GL-003',
      title: 'Fire & Smoke Emergency',
      category: 'Fire',
      steps: [
        'Stay low under smoke where cleaner air remains.',
        'Check doors for heat with the back of your hand before opening.',
        'Use the nearest marked exit and assemble at the shelter muster point.',
        'Never re-enter a burning building for personal belongings.',
      ],
    ),
    SafetyGuideline(
      id: 'GL-004',
      title: 'Shelter Hygiene & Medical Care',
      category: 'Health',
      steps: [
        'Use boiled or bottled drinking water only.',
        'Report fever, dehydration, or injuries to shelter medical staff immediately.',
        'Sanitize hands before meals and after using shared facilities.',
        'Keep emergency prescriptions labeled and accessible.',
      ],
    ),
  ];

  static const List<ResponseProtocol> _protocols = [
    ResponseProtocol(
      phase: 'Before',
      summary: 'Preparedness & Early Readiness',
      actions: [
        'Identify your nearest open CAPORA shelters and primary evacuation routes.',
        'Prepare a 72-hour emergency kit (water, dry rations, flashlight, first aid, power bank).',
        'Verify family emergency contacts and register dependents in CAPORA.',
        'Monitor official CAPORA advisory and warning alerts.',
      ],
    ),
    ResponseProtocol(
      phase: 'During',
      summary: 'Active Incident Response',
      actions: [
        'Follow evacuation orders immediately and check live shelter capacity in CAPORA.',
        'Reserve shelter space for your household to guarantee allocation.',
        'Keep emergency lines clear for critical rescue dispatches.',
        'Follow shelter coordinator instructions upon arrival.',
      ],
    ),
    ResponseProtocol(
      phase: 'After',
      summary: 'Recovery & Safe Return',
      actions: [
        'Wait for official clearance before returning to affected zones.',
        'Check structural, electrical, and water safety before re-entering buildings.',
        'Update your shelter check-out status so spaces reopen for others in need.',
        'Report damaged infrastructure or urgent supply shortages via CAPORA.',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Safety & Response'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.menu_book), text: 'Safety Guidelines'),
              Tab(icon: Icon(Icons.playlist_add_check), text: 'Before / During / After'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _guidelines.length,
              itemBuilder: (context, i) {
                final g = _guidelines[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ExpansionTile(
                    initiallyExpanded: i == 0,
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.primary,
                      child: Icon(Icons.health_and_safety, color: Colors.white),
                    ),
                    title: Text(g.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(g.category),
                    children: g.steps.asMap().entries.map((entry) {
                      return ListTile(
                        leading: CircleAvatar(
                          radius: 13,
                          backgroundColor: AppColors.primary.withOpacity(0.12),
                          child: Text('${entry.key + 1}', style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
                        ),
                        title: Text(entry.value),
                      );
                    }).toList(),
                  ),
                );
              },
            ),
            ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _protocols.length,
              itemBuilder: (context, i) {
                final p = _protocols[i];
                final color = i == 0 ? AppColors.secondary : (i == 1 ? AppColors.error : AppColors.success);
                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
                              child: Text(p.phase.toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: Text(p.summary, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ...p.actions.map((a) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(Icons.check_circle, size: 18, color: color),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(a)),
                                ],
                              ),
                            )),
                      ],
                    ),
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
