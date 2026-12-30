import 'package:uuid/uuid.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/resource_item.dart';

class ResourceRemoteDataSource {
  final ApiClient _api;
  ResourceRemoteDataSource(this._api);

  static final List<ResourceItem> _seed = [
    const ResourceItem(id: 'RES-001', shelterId: 'SH-001', shelterName: 'Central Relief Camp', category: 'Water', name: 'Drinking Water Bottles (1L)', quantity: 1200, unit: 'bottles', minThreshold: 200),
    const ResourceItem(id: 'RES-002', shelterId: 'SH-001', shelterName: 'Central Relief Camp', category: 'Food', name: 'Dry Ration Packs', quantity: 450, unit: 'packs', minThreshold: 100),
    const ResourceItem(id: 'RES-003', shelterId: 'SH-001', shelterName: 'Central Relief Camp', category: 'Medicine', name: 'First Aid & Trauma Kits', quantity: 45, unit: 'kits', minThreshold: 15),
    const ResourceItem(id: 'RES-004', shelterId: 'SH-002', shelterName: 'Northside Community Hall', category: 'Water', name: 'Drinking Water Cans (20L)', quantity: 14, unit: 'cans', minThreshold: 20),
    const ResourceItem(id: 'RES-005', shelterId: 'SH-003', shelterName: 'Riverside School Shelter', category: 'Supplies', name: 'Thermal Blankets', quantity: 300, unit: 'units', minThreshold: 50),
    const ResourceItem(id: 'RES-006', shelterId: 'SH-004', shelterName: 'Hilltop Temple Refuge', category: 'Medicine', name: 'Oral Rehydration Salts', quantity: 180, unit: 'sachets', minThreshold: 40),
  ];

  Future<List<ResourceItem>> getResources() async {
    try {
      final data = await _api.get('/resources');
      return (data as List).map((e) => ResourceItem.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return List.unmodifiable(_seed);
    }
  }

  Future<ResourceItem> addResource(ResourceItem item) async {
    try {
      final data = await _api.post('/resources', item.toJson());
      return ResourceItem.fromJson(data as Map<String, dynamic>);
    } catch (_) {
      final created = ResourceItem(
        id: item.id.isEmpty ? 'RES-${const Uuid().v4().substring(0, 4).toUpperCase()}' : item.id,
        shelterId: item.shelterId,
        shelterName: item.shelterName,
        category: item.category,
        name: item.name,
        quantity: item.quantity,
        unit: item.unit,
        minThreshold: item.minThreshold,
      );
      _seed.add(created);
      return created;
    }
  }

  Future<ResourceItem> updateQuantity(String id, int quantity) async {
    try {
      final data = await _api.put('/resources/$id', {'quantity': quantity});
      return ResourceItem.fromJson(data as Map<String, dynamic>);
    } catch (_) {
      final idx = _seed.indexWhere((r) => r.id == id);
      if (idx != -1) {
        _seed[idx] = _seed[idx].copyWith(quantity: quantity < 0 ? 0 : quantity);
        return _seed[idx];
      }
      rethrow;
    }
  }
}
