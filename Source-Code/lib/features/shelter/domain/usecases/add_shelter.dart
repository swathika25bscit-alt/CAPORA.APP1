import '../entities/shelter.dart';
import '../repositories/shelter_repository.dart';

class AddShelter {
  final ShelterRepository _repo;
  AddShelter(this._repo);
  Future<Shelter> call(Shelter shelter) => _repo.addShelter(shelter);
}
