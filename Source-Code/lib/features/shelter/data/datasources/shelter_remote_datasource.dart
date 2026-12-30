import 'package:uuid/uuid.dart';
import '../../../../core/network/api_client.dart';
import '../models/shelter_model.dart';

class ShelterRemoteDataSource {
  final ApiClient _api;
  ShelterRemoteDataSource(this._api);

  static final List<Map<String, dynamic>> _seed = [
    {
      'id': 'SH-001', 'name': 'Central Relief Camp', 'address': '12, Gandhi Road',
      'district': 'Colombo', 'capacity': 500, 'occupied': 342,
      'latitude': 6.9271, 'longitude': 79.8612, 'active': true,
      'resources': ['Water', 'Food', 'Medical', 'Blankets'],
    },
    {
      'id': 'SH-002', 'name': 'Northside Community Hall', 'address': '45, Main Street',
      'district': 'Colombo', 'capacity': 250, 'occupied': 250,
      'latitude': 6.9430, 'longitude': 79.8584, 'active': true,
      'resources': ['Water', 'Food'],
    },
    {
      'id': 'SH-003', 'name': 'Riverside School Shelter', 'address': '8, River Bend',
      'district': 'Gampaha', 'capacity': 400, 'occupied': 120,
      'latitude': 7.0430, 'longitude': 79.9930, 'active': true,
      'resources': ['Water', 'Food', 'Medical', 'Sanitation'],
    },
    {
      'id': 'SH-004', 'name': 'Hilltop Temple Refuge', 'address': 'Kandy Road',
      'district': 'Kandy', 'capacity': 180, 'occupied': 64,
      'latitude': 7.2906, 'longitude': 80.6337, 'active': true,
      'resources': ['Food', 'Blankets'],
    },
    {
      'id': 'SH-005', 'name': 'Coastal Safe Haven', 'address': '22, Beach Front',
      'district': 'Galle', 'capacity': 320, 'occupied': 95,
      'latitude': 6.0535, 'longitude': 80.2210, 'active': true,
      'resources': ['Water', 'Food', 'Medical', 'Power'],
    },
  ];

  Future<List<ShelterModel>> getShelters() async {
    try {
      final data = await _api.get('/shelters');
      final list = (data as List).cast<Map<String, dynamic>>();
      return list.map(ShelterModel.fromJson).toList();
    } catch (_) {
      return _seed.map(ShelterModel.fromJson).toList();
    }
  }

  Future<ShelterModel> addShelter(ShelterModel shelter) async {
    try {
      final data = await _api.post('/shelters', shelter.toJson());
      return ShelterModel.fromJson(data as Map<String, dynamic>);
    } catch (_) {
      final model = ShelterModel(
        id: shelter.id.isEmpty ? 'SH-${const Uuid().v4().substring(0, 4).toUpperCase()}' : shelter.id,
        name: shelter.name, address: shelter.address, district: shelter.district,
        capacity: shelter.capacity, occupied: shelter.occupied,
        latitude: shelter.latitude, longitude: shelter.longitude,
        active: shelter.active, resources: shelter.resources,
      );
      _seed.add(model.toJson());
      return model;
    }
  }

  Future<ShelterModel?> patchShelter(String id, Map<String, dynamic> patch) async {
    try {
      final data = await _api.patch('/shelters/$id/capacity', patch);
      return ShelterModel.fromJson(data as Map<String, dynamic>);
    } catch (_) {
      final idx = _seed.indexWhere((e) => e['id'] == id);
      if (idx == -1) return null;
      _seed[idx] = {..._seed[idx], ...patch};
      return ShelterModel.fromJson(_seed[idx]);
    }
  }
}
