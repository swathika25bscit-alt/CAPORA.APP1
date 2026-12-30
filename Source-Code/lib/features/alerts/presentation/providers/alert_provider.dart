import 'package:flutter/foundation.dart';
import '../../data/datasources/alert_remote_datasource.dart';
import '../../domain/entities/emergency_alert.dart';

class AlertProvider extends ChangeNotifier {
  final AlertRemoteDataSource _ds;
  AlertProvider(this._ds);

  List<EmergencyAlert> _alerts = [];
  List<EmergencyAlert> get alerts => _alerts;
  bool _loading = false;
  bool get loading => _loading;

  int get criticalCount => _alerts.where((a) => a.severity == 'Critical' && a.active).length;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    try {
      _alerts = await _ds.getAlerts();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> broadcast(EmergencyAlert alert) async {
    final created = await _ds.createAlert(alert);
    _alerts = [created, ..._alerts];
    notifyListeners();
  }

  Future<void> dismiss(String id) async {
    await _ds.deleteAlert(id);
    _alerts = _alerts.where((a) => a.id != id).toList();
    notifyListeners();
  }
}
