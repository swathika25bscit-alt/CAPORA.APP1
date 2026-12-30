import 'package:uuid/uuid.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/emergency_alert.dart';

class AlertRemoteDataSource {
  final ApiClient _api;
  AlertRemoteDataSource(this._api);

  static final List<EmergencyAlert> _seed = [
    const EmergencyAlert(
      id: 'ALT-001',
      title: 'Flash Flood Warning — Kelani Basin',
      message: 'Rising river levels detected. Residents in low-lying zones should relocate to Central Relief Camp or Riverside School Shelter.',
      severity: 'Critical',
      district: 'Colombo',
      issuedAt: '2026-12-30T10:00:00Z',
    ),
    const EmergencyAlert(
      id: 'ALT-002',
      title: 'Northside Hall at Full Capacity',
      message: 'Northside Community Hall has reached 100% capacity. Redirect incoming evacuees to SH-001 or SH-003.',
      severity: 'Warning',
      district: 'Colombo',
      issuedAt: '2026-12-30T09:30:00Z',
    ),
    const EmergencyAlert(
      id: 'ALT-003',
      title: 'Medical Supply Convoy Dispatched',
      message: 'Additional first aid kits and drinking water en route to Gampaha and Kandy shelters.',
      severity: 'Advisory',
      district: 'All Districts',
      issuedAt: '2026-12-30T08:45:00Z',
    ),
  ];

  Future<List<EmergencyAlert>> getAlerts() async {
    try {
      final data = await _api.get('/alerts');
      return (data as List).map((e) => EmergencyAlert.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return List.unmodifiable(_seed);
    }
  }

  Future<EmergencyAlert> createAlert(EmergencyAlert alert) async {
    try {
      final data = await _api.post('/alerts', alert.toJson());
      return EmergencyAlert.fromJson(data as Map<String, dynamic>);
    } catch (_) {
      final created = EmergencyAlert(
        id: 'ALT-${const Uuid().v4().substring(0, 4).toUpperCase()}',
        title: alert.title,
        message: alert.message,
        severity: alert.severity,
        district: alert.district,
        issuedAt: DateTime.now().toUtc().toIso8601String(),
      );
      _seed.insert(0, created);
      return created;
    }
  }

  Future<void> deleteAlert(String id) async {
    try {
      await _api.delete('/alerts/$id');
    } catch (_) {
      _seed.removeWhere((a) => a.id == id);
    }
  }
}
