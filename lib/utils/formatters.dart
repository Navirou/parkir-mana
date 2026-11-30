import 'package:intl/intl.dart';
import 'package:parkir_mana/app/data/models/app_settings.dart';

class AppFormatters {
  AppFormatters._();

  static String formatCountdown(Duration duration) {
    final totalSeconds = duration.isNegative ? 0 : duration.inSeconds;
    final hours = (totalSeconds ~/ 3600).toString().padLeft(2, '0');
    final minutes = ((totalSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  static String formatClock(DateTime dateTime) {
    return DateFormat('HH:mm').format(dateTime);
  }

  static String formatDateTime(DateTime dateTime) {
    return DateFormat('d MMM, HH:mm').format(dateTime);
  }

  static String formatDurationShort(Duration duration) {
    final totalMinutes = duration.inMinutes < 1 ? 1 : duration.inMinutes;
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (hours == 0) return '$minutes mnt';
    if (minutes == 0) return '$hours jam';
    return '$hours jam $minutes mnt';
  }

  static String formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.round()} m';
    }
    final km = (meters / 1000).toStringAsFixed(1).replaceAll('.', ',');
    return '$km km';
  }

  static String formatCoordinates(double latitude, double longitude) {
    return '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';
  }

  static String bearingToCardinal(double degrees) {
    final normalized = ((degrees % 360) + 360) % 360;
    const directions = [
      'Utara',
      'Timur Laut',
      'Timur',
      'Tenggara',
      'Selatan',
      'Barat Daya',
      'Barat',
      'Barat Laut',
    ];
    final index = ((normalized + 22.5) ~/ 45) % 8;
    return directions[index];
  }

  static int calculateParkingFee({
    required Duration elapsed,
    required String vehicleType,
    required AppSettings settings,
  }) {
    final firstRate = vehicleType == 'mobil'
        ? settings.carFirstHourRate
        : settings.motorFirstHourRate;
    final nextRate = vehicleType == 'mobil'
        ? settings.carNextHourRate
        : settings.motorNextHourRate;

    final totalMinutes = elapsed.inMinutes;
    if (totalMinutes <= 60) return firstRate;

    final extraHours = ((totalMinutes - 60) / 60).ceil();
    return firstRate + (extraHours * nextRate);
  }

  static String formatRupiah(int amount) {
    final formatted = NumberFormat('#,###', 'en_US')
        .format(amount)
        .replaceAll(',', '.');
    return 'Rp $formatted';
  }

  static String formatFileSize(int bytes) {
    if (bytes < 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      final kb = (bytes / 1024).round();
      return '$kb KB';
    }
    final mb = (bytes / (1024 * 1024)).toStringAsFixed(1).replaceAll('.', ',');
    return '$mb MB';
  }
}
