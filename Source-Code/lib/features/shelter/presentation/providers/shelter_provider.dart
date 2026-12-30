import 'package:flutter/foundation.dart';
import '../../data/datasources/shelter_remote_datasource.dart';
import '../../domain/entities/shelter.dart';
import '../../domain/usecases/get_shelters.dart';
import '../../domain/usecases/add_shelter.dart';

enum ShelterSort { mostAvailable, nameAsc, lowestOccupancy }

class ShelterProvider extends ChangeNotifier {
  final GetShelters _getShelters;
  final AddShelter _addShelter;
  final ShelterRemoteDataSource? _ds;

  ShelterProvider(this._getShelters, this._addShelter, [this._ds]);

  List<Shelter> _shelters = [];
  List<Shelter> get shelters => _shelters;
  bool _loading = false;
  bool get loading => _loading;
  String? _error;
  String? get error => _error;
  String _query = '';
  String get query => _query;
  bool _onlyOpen = false;
  bool get onlyOpen => _onlyOpen;
  ShelterSort _sort = ShelterSort.mostAvailable;
  ShelterSort get sort => _sort;

  List<Shelter> get filtered {
    var list = _shelters.toList();
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      list = list.where((s) =>
        s.name.toLowerCase().contains(q) ||
        s.district.toLowerCase().contains(q) ||
        s.address.toLowerCase().contains(q)).toList();
    }
    if (_onlyOpen) {
      list = list.where((s) => s.status == 'Open').toList();
    }
    switch (_sort) {
      case ShelterSort.mostAvailable:
        list.sort((a, b) => b.available.compareTo(a.available));
        break;
      case ShelterSort.nameAsc:
        list.sort((a, b) => a.name.compareTo(b.name));
        break;
      case ShelterSort.lowestOccupancy:
        list.sort((a, b) => a.occupancyRate.compareTo(b.occupancyRate));
        break;
    }
    return list;
  }

  int get totalCapacity => _shelters.fold(0, (sum, s) => sum + s.capacity);
  int get totalOccupied => _shelters.fold(0, (sum, s) => sum + s.occupied);
  int get totalAvailable => _shelters.fold(0, (sum, s) => sum + s.available);

  Future<void> load({String? district}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _shelters = await _getShelters(district: district);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Shelter?> add(Shelter shelter) async {
    try {
      final created = await _addShelter(shelter);
      _shelters = [..._shelters, created];
      notifyListeners();
      return created;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<void> updateOccupancy(String id, int occupied) async {
    final updated = await _ds?.patchShelter(id, {'occupied': occupied});
    if (updated != null) {
      _shelters = _shelters.map((s) => s.id == id ? updated : s).toList();
      notifyListeners();
    } else {
      _shelters = _shelters.map((s) => s.id == id ? s.copyWith(occupied: occupied) : s).toList();
      notifyListeners();
    }
  }

  Future<void> toggleActive(String id, bool active) async {
    final updated = await _ds?.patchShelter(id, {'active': active});
    if (updated != null) {
      _shelters = _shelters.map((s) => s.id == id ? updated : s).toList();
      notifyListeners();
    } else {
      _shelters = _shelters.map((s) => s.id == id ? s.copyWith(active: active) : s).toList();
      notifyListeners();
    }
  }

  void setQuery(String q) { _query = q; notifyListeners(); }
  void setOnlyOpen(bool v) { _onlyOpen = v; notifyListeners(); }
  void setSort(ShelterSort s) { _sort = s; notifyListeners(); }
}
