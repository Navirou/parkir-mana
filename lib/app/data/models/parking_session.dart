class ParkingSession {
  static const pricingProgressive = 'progressive';
  static const pricingFlat = 'flat';

  const ParkingSession({
    required this.id,
    required this.latitude,
    required this.longitude,
    this.photoPath,
    this.address,
    this.note,
    this.vehicleType = 'motor',
    this.pricingMode = pricingProgressive,
    required this.startAt,
    this.endAt,
    this.reminderMinutes = 10,
    this.estimatedFee,
    this.status = 'active',
    this.finishedAt,
  });

  final String id;
  final double latitude;
  final double longitude;
  final String? photoPath;
  final String? address;
  final String? note;
  final String vehicleType; // 'motor' atau 'mobil'
  final String pricingMode; // 'progressive' (per jam) atau 'flat' (konser/event)
  final DateTime startAt;
  final DateTime? endAt;
  final int reminderMinutes;
  final int? estimatedFee;
  final String status; // 'active' atau 'finished'
  final DateTime? finishedAt;

  bool get isActive => status == 'active';
  bool get hasTimer => endAt != null;
  bool get hasPhoto => photoPath != null && photoPath!.isNotEmpty;
  bool get isFlatRate => pricingMode == pricingFlat;

  bool get isExpired {
    if (endAt == null) return false;
    return DateTime.now().isAfter(endAt!);
  }

  Duration get elapsed {
    final end = finishedAt ?? DateTime.now();
    final diff = end.difference(startAt);
    return diff.isNegative ? Duration.zero : diff;
  }

  ParkingSession copyWith({
    String? id,
    double? latitude,
    double? longitude,
    String? photoPath,
    bool clearPhoto = false,
    String? address,
    String? note,
    String? vehicleType,
    String? pricingMode,
    DateTime? startAt,
    DateTime? endAt,
    bool clearEndAt = false,
    int? reminderMinutes,
    int? estimatedFee,
    String? status,
    DateTime? finishedAt,
  }) {
    return ParkingSession(
      id: id ?? this.id,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      address: address ?? this.address,
      note: note ?? this.note,
      vehicleType: vehicleType ?? this.vehicleType,
      pricingMode: pricingMode ?? this.pricingMode,
      startAt: startAt ?? this.startAt,
      endAt: clearEndAt ? null : (endAt ?? this.endAt),
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      estimatedFee: estimatedFee ?? this.estimatedFee,
      status: status ?? this.status,
      finishedAt: finishedAt ?? this.finishedAt,
    );
  }

  factory ParkingSession.fromJson(Map<String, dynamic> json) {
    return ParkingSession(
      id: json['id'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      photoPath: json['photoPath'] as String?,
      address: json['address'] as String?,
      note: json['note'] as String?,
      vehicleType: (json['vehicleType'] as String?) ?? 'motor',
      pricingMode: (json['pricingMode'] as String?) ?? pricingProgressive,
      startAt: DateTime.parse(json['startAt'] as String),
      endAt: json['endAt'] != null ? DateTime.parse(json['endAt'] as String) : null,
      reminderMinutes: (json['reminderMinutes'] as int?) ?? 10,
      estimatedFee: json['estimatedFee'] as int?,
      status: (json['status'] as String?) ?? 'active',
      finishedAt: json['finishedAt'] != null
          ? DateTime.parse(json['finishedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'latitude': latitude,
      'longitude': longitude,
      'photoPath': photoPath,
      'address': address,
      'note': note,
      'vehicleType': vehicleType,
      'pricingMode': pricingMode,
      'startAt': startAt.toIso8601String(),
      'endAt': endAt?.toIso8601String(),
      'reminderMinutes': reminderMinutes,
      'estimatedFee': estimatedFee,
      'status': status,
      'finishedAt': finishedAt?.toIso8601String(),
    };
  }
}
