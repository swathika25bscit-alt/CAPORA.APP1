class Shelter {
  final String id;
  final String name;
  final String address;
  final String district;
  final int capacity;
  final int occupied;
  final double latitude;
  final double longitude;
  final bool active;
  final List<String> resources;

  const Shelter({
    required this.id,
    required this.name,
    required this.address,
    required this.district,
    required this.capacity,
    required this.occupied,
    required this.latitude,
    required this.longitude,
    required this.active,
    this.resources = const [],
  });

  int get available => capacity - occupied > 0 ? capacity - occupied : 0;
  double get occupancyRate => capacity == 0 ? 0 : occupied / capacity * 100;
  String get status => !active ? 'Closed' : available == 0 ? 'Full' : 'Open';

  Shelter copyWith({
    String? id, String? name, String? address, String? district, int? capacity,
    int? occupied, double? latitude, double? longitude, bool? active, List<String>? resources,
  }) => Shelter(
        id: id ?? this.id,
        name: name ?? this.name,
        address: address ?? this.address,
        district: district ?? this.district,
        capacity: capacity ?? this.capacity,
        occupied: occupied ?? this.occupied,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        active: active ?? this.active,
        resources: resources ?? this.resources,
      );
}
