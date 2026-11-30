class UserAccount {
  const UserAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    this.defaultVehicle = 'motor',
    this.plateNumber,
    this.isGuest = false,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final String defaultVehicle; // 'motor' | 'mobil'
  final String? plateNumber;
  final bool isGuest;
  final DateTime createdAt;

  factory UserAccount.guest() {
    return UserAccount(
      id: 'guest',
      name: 'Tamu',
      email: '',
      passwordHash: '',
      defaultVehicle: 'motor',
      isGuest: true,
      createdAt: DateTime.now(),
    );
  }

  String get firstName {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Pengguna';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'PM';
    if (parts.length == 1) {
      final word = parts.first;
      return word.substring(0, word.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  UserAccount copyWith({
    String? id,
    String? name,
    String? email,
    String? passwordHash,
    String? defaultVehicle,
    String? plateNumber,
    bool clearPlateNumber = false,
    bool? isGuest,
    DateTime? createdAt,
  }) {
    return UserAccount(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      defaultVehicle: defaultVehicle ?? this.defaultVehicle,
      plateNumber:
          clearPlateNumber ? null : (plateNumber ?? this.plateNumber),
      isGuest: isGuest ?? this.isGuest,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Pengguna',
      email: json['email'] as String? ?? '',
      passwordHash: json['passwordHash'] as String? ?? '',
      defaultVehicle: json['defaultVehicle'] as String? ?? 'motor',
      plateNumber: json['plateNumber'] as String?,
      isGuest: json['isGuest'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'passwordHash': passwordHash,
      'defaultVehicle': defaultVehicle,
      'plateNumber': plateNumber,
      'isGuest': isGuest,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
