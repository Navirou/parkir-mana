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
    String pricingMode = 'progressive',
  }) {
    if (pricingMode == 'flat') {
      return vehicleType == 'mobil'
          ? settings.eventCarFlatRate
          : settings.eventMotorFlatRate;
    }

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

  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static const List<String> _fullMonths = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const List<String> _weekdays = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static String formatShortMonth(int month) => _shortMonths[month - 1];

  static String formatFullMonth(int month) => _fullMonths[month - 1];

  static String formatWeekday(DateTime date) => _weekdays[date.weekday - 1];

  static String formatDayDate(DateTime date) {
    final dayName = formatWeekday(date);
    final monthName = formatShortMonth(date.month);
    return '$dayName, ${date.day} $monthName ${date.year}';
  }

  static String formatWeekRange(DateTime start, DateTime end) {
    final startMonth = formatShortMonth(start.month);
    final endMonth = formatShortMonth(end.month);
    if (start.year == end.year && start.month == end.month) {
      return '${start.day} - ${end.day} $endMonth ${end.year}';
    }
    if (start.year == end.year) {
      return '${start.day} $startMonth - ${end.day} $endMonth ${end.year}';
    }
    return '${start.day} $startMonth ${start.year} - ${end.day} $endMonth ${end.year}';
  }

  static String formatMonthYear(DateTime date) {
    return '${formatFullMonth(date.month)} ${date.year}';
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
