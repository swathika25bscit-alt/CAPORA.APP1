import 'package:flutter/foundation.dart';
import '../../data/datasources/resource_remote_datasource.dart';
import '../../domain/entities/resource_item.dart';

class ResourceProvider extends ChangeNotifier {
  final ResourceRemoteDataSource _ds;
  ResourceProvider(this._ds);

  List<ResourceItem> _items = [];
  List<ResourceItem> get items => _items;
  String _category = 'All';
  String get category => _category;
  bool _loading = false;
  bool get loading => _loading;

  List<ResourceItem> get filtered {
    if (_category == 'All') return _items;
    return _items.where((r) => r.category.toLowerCase() == _category.toLowerCase()).toList();
  }

  int get lowStockCount => _items.where((r) => r.stockStatus != 'Adequate').length;
  int get totalUnits => _items.fold(0, (sum, r) => sum + r.quantity);

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    try {
      _items = await _ds.getResources();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void setCategory(String cat) {
    _category = cat;
    notifyListeners();
  }

  Future<void> addResource(ResourceItem item) async {
    final created = await _ds.addResource(item);
    _items = [..._items, created];
    notifyListeners();
  }

  Future<void> adjustQuantity(String id, int newQuantity) async {
    final clamped = newQuantity < 0 ? 0 : newQuantity;
    final updated = await _ds.updateQuantity(id, clamped);
    _items = _items.map((r) => r.id == id ? updated : r).toList();
    notifyListeners();
  }
}
