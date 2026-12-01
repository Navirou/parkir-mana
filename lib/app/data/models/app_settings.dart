class AppSettings {
  const AppSettings({
    this.reminderMinutes = 10,
    this.defaultDurationMinutes = 120,
    this.isDarkMode = false,
    this.motorFirstHourRate = 3000,
    this.motorNextHourRate = 2000,
    this.carFirstHourRate = 5000,
    this.carNextHourRate = 3000,
    this.eventMotorFlatRate = 5000,
    this.eventCarFlatRate = 10000,
  });

  final int reminderMinutes;
  final int defaultDurationMinutes; // 0 berarti tanpa timer
  final bool isDarkMode;
  final int motorFirstHourRate;
  final int motorNextHourRate;
  final int carFirstHourRate;
  final int carNextHourRate;
  final int eventMotorFlatRate;
  final int eventCarFlatRate;

  AppSettings copyWith({
    int? reminderMinutes,
    int? defaultDurationMinutes,
    bool? isDarkMode,
    int? motorFirstHourRate,
    int? motorNextHourRate,
    int? carFirstHourRate,
    int? carNextHourRate,
    int? eventMotorFlatRate,
    int? eventCarFlatRate,
  }) {
    return AppSettings(
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      defaultDurationMinutes:
          defaultDurationMinutes ?? this.defaultDurationMinutes,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      motorFirstHourRate: motorFirstHourRate ?? this.motorFirstHourRate,
      motorNextHourRate: motorNextHourRate ?? this.motorNextHourRate,
      carFirstHourRate: carFirstHourRate ?? this.carFirstHourRate,
      carNextHourRate: carNextHourRate ?? this.carNextHourRate,
      eventMotorFlatRate: eventMotorFlatRate ?? this.eventMotorFlatRate,
      eventCarFlatRate: eventCarFlatRate ?? this.eventCarFlatRate,
    );
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      reminderMinutes: (json['reminderMinutes'] as int?) ?? 10,
      defaultDurationMinutes: (json['defaultDurationMinutes'] as int?) ?? 120,
      isDarkMode: (json['isDarkMode'] as bool?) ?? false,
      motorFirstHourRate: (json['motorFirstHourRate'] as int?) ?? 3000,
      motorNextHourRate: (json['motorNextHourRate'] as int?) ?? 2000,
      carFirstHourRate: (json['carFirstHourRate'] as int?) ?? 5000,
      carNextHourRate: (json['carNextHourRate'] as int?) ?? 3000,
      eventMotorFlatRate: (json['eventMotorFlatRate'] as int?) ?? 5000,
      eventCarFlatRate: (json['eventCarFlatRate'] as int?) ?? 10000,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reminderMinutes': reminderMinutes,
      'defaultDurationMinutes': defaultDurationMinutes,
      'isDarkMode': isDarkMode,
      'motorFirstHourRate': motorFirstHourRate,
      'motorNextHourRate': motorNextHourRate,
      'carFirstHourRate': carFirstHourRate,
      'carNextHourRate': carNextHourRate,
      'eventMotorFlatRate': eventMotorFlatRate,
      'eventCarFlatRate': eventCarFlatRate,
    };
  }
}
