import '../../domain/entities/shelter.dart';
import '../../domain/repositories/shelter_repository.dart';
import '../datasources/shelter_remote_datasource.dart';
import '../models/shelter_model.dart';

class ShelterRepositoryImpl implements ShelterRepository {
  final ShelterRemoteDataSource _ds;
  ShelterRepositoryImpl(this._ds);

  @override
  Future<List<Shelter>> getShelters({String? district, bool onlyOpen = false}) async {
    var list = await _ds.getShelters();
    if (district != null && district.isNotEmpty) {
      list = list.where((s) => s.district.toLowerCase() == district.toLowerCase()).toList();
    }
    if (onlyOpen) {
      list = list.where((s) => s.active && s.occupied < s.capacity).toList();
    }
    return list;
  }

  @override
  Future<Shelter> getShelter(String id) async {
    final list = await _ds.getShelters();
    return list.firstWhere((s) => s.id == id);
  }

  @override
  Future<Shelter> addShelter(Shelter shelter) async {
    final model = shelter is ShelterModel
        ? shelter
        : ShelterModel(
            id: shelter.id, name: shelter.name, address: shelter.address,
            district: shelter.district, capacity: shelter.capacity, occupied: shelter.occupied,
            latitude: shelter.latitude, longitude: shelter.longitude,
            active: shelter.active, resources: shelter.resources);
    return _ds.addShelter(model);
  }

  @override
  Future<Shelter> updateOccupancy(String id, int occupied) async {
    final existing = await getShelter(id);
    return addShelter(existing.copyWith(occupied: occupied));
  }
}
