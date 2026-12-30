class Booking {
  final String id;
  final String shelterId;
  final String shelterName;
  final String residentName;
  final int members;
  final String contact;
  final String status;
  final DateTime createdAt;

  const Booking({
    required this.id, required this.shelterId, required this.shelterName,
    required this.residentName, required this.members, required this.contact,
    required this.status, required this.createdAt,
  });

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
        id: json['id']?.toString() ?? '',
        shelterId: json['shelterId']?.toString() ?? '',
        shelterName: json['shelterName']?.toString() ?? '',
        residentName: json['residentName']?.toString() ?? '',
        members: (json['members'] as num?)?.toInt() ?? 1,
        contact: json['contact']?.toString() ?? '',
        status: json['status']?.toString() ?? 'Confirmed',
        createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'id': id, 'shelterId': shelterId, 'shelterName': shelterName,
        'residentName': residentName, 'members': members, 'contact': contact,
        'status': status, 'createdAt': createdAt.toIso8601String(),
      };
}
