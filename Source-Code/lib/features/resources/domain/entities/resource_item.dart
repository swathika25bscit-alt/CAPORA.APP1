class ResourceItem {
  final String id;
  final String shelterId;
  final String shelterName;
  final String category;
  final String name;
  final int quantity;
  final String unit;
  final int minThreshold;
  final String updatedAt;

  const ResourceItem({
    required this.id,
    required this.shelterId,
    required this.shelterName,
    required this.category,
    required this.name,
    required this.quantity,
    required this.unit,
    this.minThreshold = 20,
    this.updatedAt = '',
  });

  String get stockStatus {
    if (quantity <= 0) return 'Out of Stock';
    if (quantity <= minThreshold) return 'Low';
    return 'Adequate';
  }

  factory ResourceItem.fromJson(Map<String, dynamic> json) => ResourceItem(
        id: json['id']?.toString() ?? '',
        shelterId: json['shelterId']?.toString() ?? '',
        shelterName: json['shelterName']?.toString() ?? '',
        category: json['category']?.toString() ?? 'Supplies',
        name: json['name']?.toString() ?? '',
        quantity: (json['quantity'] as num?)?.toInt() ?? 0,
        unit: json['unit']?.toString() ?? 'units',
        minThreshold: (json['minThreshold'] as num?)?.toInt() ?? 20,
        updatedAt: json['updatedAt']?.toString() ?? '',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'shelterId': shelterId,
        'shelterName': shelterName,
        'category': category,
        'name': name,
        'quantity': quantity,
        'unit': unit,
        'minThreshold': minThreshold,
        'updatedAt': updatedAt,
      };

  ResourceItem copyWith({int? quantity}) => ResourceItem(
        id: id,
        shelterId: shelterId,
        shelterName: shelterName,
        category: category,
        name: name,
        quantity: quantity ?? this.quantity,
        unit: unit,
        minThreshold: minThreshold,
        updatedAt: updatedAt,
      );
}
