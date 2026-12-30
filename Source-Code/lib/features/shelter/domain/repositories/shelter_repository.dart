import '../entities/shelter.dart';

abstract class ShelterRepository {
  Future<List<Shelter>> getShelters({String? district, bool onlyOpen = false});
  Future<Shelter> getShelter(String id);
  Future<Shelter> addShelter(Shelter shelter);
  Future<Shelter> updateOccupancy(String id, int occupied);
}
