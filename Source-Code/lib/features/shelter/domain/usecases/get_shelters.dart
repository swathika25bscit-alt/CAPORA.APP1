import '../entities/shelter.dart';
import '../repositories/shelter_repository.dart';

class GetShelters {
  final ShelterRepository _repo;
  GetShelters(this._repo);
  Future<List<Shelter>> call({String? district, bool onlyOpen = false}) =>
      _repo.getShelters(district: district, onlyOpen: onlyOpen);
}
