import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/shelter.dart';
import '../providers/shelter_provider.dart';
import 'shelter_detail_page.dart';

class ShelterMapPage extends StatefulWidget {
  const ShelterMapPage({super.key});
  @override
  State<ShelterMapPage> createState() => _ShelterMapPageState();
}

class _ShelterMapPageState extends State<ShelterMapPage> {
  Shelter? _selected;

  @override
  Widget build(BuildContext context) {
    final shelters = context.watch<ShelterProvider>().filtered;
    if (_selected == null && shelters.isNotEmpty) {
      _selected = shelters.first;
    }

    final minLat = shelters.isEmpty ? 6.0 : shelters.map((s) => s.latitude).reduce(math.min) - 0.15;
    final maxLat = shelters.isEmpty ? 7.5 : shelters.map((s) => s.latitude).reduce(math.max) + 0.15;
    final minLng = shelters.isEmpty ? 79.5 : shelters.map((s) => s.longitude).reduce(math.min) - 0.15;
    final maxLng = shelters.isEmpty ? 81.0 : shelters.map((s) => s.longitude).reduce(math.max) + 0.15;

    return Scaffold(
      appBar: AppBar(title: const Text('Interactive Shelter Locator')),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final h = constraints.maxHeight;
                return InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 3.5,
                  child: Stack(
                    children: [
                      CustomPaint(
                        size: Size(w, h),
                        painter: _MapGridPainter(),
                      ),
                      ...shelters.map((s) {
                        final nx = (s.longitude - minLng) / math.max(0.01, maxLng - minLng);
                        final ny = 1.0 - (s.latitude - minLat) / math.max(0.01, maxLat - minLat);
                        final left = (nx * (w - 80)) + 20;
                        final top = (ny * (h - 80)) + 20;
                        final color = s.status == 'Open'
                            ? AppColors.success
                            : (s.status == 'Full' ? AppColors.error : Colors.grey);
                        final isSelected = _selected?.id == s.id;
                        return Positioned(
                          left: left,
                          top: top,
                          child: GestureDetector(
                            onTap: () => setState(() => _selected = s),
                            child: Column(
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: EdgeInsets.all(isSelected ? 8 : 6),
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected ? Colors.white : Colors.black26,
                                      width: isSelected ? 3 : 1.5,
                                    ),
                                    boxShadow: const [BoxShadow(blurRadius: 6, color: Colors.black26)],
                                  ),
                                  child: const Icon(Icons.home_work, color: Colors.white, size: 18),
                                ),
                                const SizedBox(height: 2),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.92),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '${s.id} (${s.available})',
                                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                );
              },
            ),
          ),
          if (_selected != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(blurRadius: 10, color: Colors.black12, offset: Offset(0, -2))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _selected!.name,
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Chip(
                        label: Text(_selected!.status),
                        backgroundColor: _selected!.status == 'Open'
                            ? AppColors.success.withOpacity(0.15)
                            : AppColors.error.withOpacity(0.15),
                      ),
                    ],
                  ),
                  Text('${_selected!.address}, ${_selected!.district}'),
                  const SizedBox(height: 4),
                  Text(
                    'GPS: ${_selected!.latitude.toStringAsFixed(4)}, ${_selected!.longitude.toStringAsFixed(4)}  •  Available: ${_selected!.available}/${_selected!.capacity} beds',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showDirections(context, _selected!),
                          icon: const Icon(Icons.directions),
                          label: const Text('Directions'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ShelterDetailPage(shelter: _selected!)),
                          ),
                          icon: const Icon(Icons.info_outline),
                          label: const Text('Details'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _showDirections(BuildContext context, Shelter s) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Directions to ${s.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Destination: ${s.address}, ${s.district}'),
            const SizedBox(height: 8),
            Text('Coordinates: ${s.latitude.toStringAsFixed(4)}, ${s.longitude.toStringAsFixed(4)}'),
            const Divider(height: 20),
            const Text('1. Head toward main arterial road in district.'),
            Text('2. Follow emergency shelter signage toward ${s.address}.'),
            Text('3. Check in at ${s.name} reception (${s.available} spaces open).'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFFEAF2F8);
    canvas.drawRect(Offset.zero & size, bg);

    final grid = Paint()
      ..color = const Color(0xFFD0DFE8)
      ..strokeWidth = 1;

    for (double x = 0; x < size.width; x += 36) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y < size.height; y += 36) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 4;
    canvas.drawLine(Offset(0, size.height * 0.45), Offset(size.width, size.height * 0.55), road);
    canvas.drawLine(Offset(size.width * 0.35, 0), Offset(size.width * 0.42, size.height), road);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
