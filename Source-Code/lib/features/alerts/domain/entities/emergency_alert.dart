class EmergencyAlert {
  final String id;
  final String title;
  final String message;
  final String severity; // Critical, Warning, Advisory
  final String district;
  final String issuedAt;
  final bool active;

  const EmergencyAlert({
    required this.id,
    required this.title,
    required this.message,
    required this.severity,
    required this.district,
    required this.issuedAt,
    this.active = true,
  });

  factory EmergencyAlert.fromJson(Map<String, dynamic> json) => EmergencyAlert(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        message: json['message']?.toString() ?? '',
        severity: json['severity']?.toString() ?? 'Warning',
        district: json['district']?.toString() ?? 'All Districts',
        issuedAt: json['issuedAt']?.toString() ?? '',
        active: json['active'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'severity': severity,
        'district': district,
        'issuedAt': issuedAt,
        'active': active,
      };
}
