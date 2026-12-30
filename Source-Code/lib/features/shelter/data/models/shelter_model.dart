import '../../domain/entities/shelter.dart';

class ShelterModel extends Shelter {
  const ShelterModel({
    required super.id,
    required super.name,
    required super.address,
    required super.district,
    required super.capacity,
    required super.occupied,
    required super.latitude,
    required super.longitude,
    required super.active,
    super.resources,
  });

  factory ShelterModel.fromJson(Map<String, dynamic> json) => ShelterModel(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? 'Unnamed Shelter',
        address: json['address']?.toString() ?? '',
        district: json['district']?.toString() ?? '',
        capacity: (json['capacity'] as num?)?.toInt() ?? 0,
        occupied: (json['occupied'] as num?)?.toInt() ?? 0,
        latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
        longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
        active: json['active'] as bool? ?? true,
        resources: (json['resources'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'address': address,
        'district': district,
        'capacity': capacity,
        'occupied': occupied,
        'latitude': latitude,
        'longitude': longitude,
        'active': active,
        'resources': resources,
      };
}
