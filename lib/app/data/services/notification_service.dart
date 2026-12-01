import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/data/models/parking_session.dart';
import 'package:parkir_mana/utils/formatters.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class NotificationService extends GetxService {
  static const String channelId = 'parkir_mana_reminder';
  static const String channelName = 'Pengingat Parkir';
  static const String channelDescription =
      'Notifikasi pengingat sebelum dan saat waktu parkir habis';

  static const String ongoingChannelId = 'parkir_mana_active';
  static const String ongoingChannelName = 'Status Parkir Aktif';
  static const String ongoingChannelDescription =
      'Menampilkan status parkir yang sedang berjalan di bilah notifikasi atas';
  static const int ongoingNotificationId = 9001;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  static int reminderIdFor(String sessionId) {
    final raw = int.tryParse(sessionId) ?? sessionId.hashCode;
    return (raw.abs() % 500000000) * 2;
  }

  static int expiredIdFor(String sessionId) => reminderIdFor(sessionId) + 1;

  static String buildOngoingTitle(ParkingSession session) {
    final vehicle = session.vehicleType == 'mobil' ? 'Mobil' : 'Motor';
    final note = session.note?.trim() ?? '';
    final address = session.address?.trim() ?? '';
    final location = note.isNotEmpty ? note : address;
    if (location.isNotEmpty) {
      return 'Parkir aktif ($vehicle) - $location';
    }
    return 'Parkir aktif ($vehicle)';
  }

  static String buildOngoingBody(ParkingSession session) {
    final endAt = session.endAt;
    if (session.hasTimer && endAt != null) {
      final endClock = AppFormatters.formatClock(endAt);
      if (session.reminderMinutes > 0) {
        return 'Berakhir pukul $endClock, pengingat ${session.reminderMinutes} mnt sebelum';
      }
      return 'Berakhir pukul $endClock';
    }
    return 'Mulai pukul ${AppFormatters.formatClock(session.startAt)}, tanpa batas waktu';
  }

  Future<NotificationService> init() async {
    if (_initialized) return this;

    _configureLocalTimezone();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _plugin.initialize(settings: initSettings);

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        channelId,
        channelName,
        description: channelDescription,
        importance: Importance.high,
      ),
    );
    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        ongoingChannelId,
        ongoingChannelName,
        description: ongoingChannelDescription,
        importance: Importance.low,
      ),
    );

    _initialized = true;
    return this;
  }

  void _configureLocalTimezone() {
    tz_data.initializeTimeZones();
    final offset = DateTime.now().timeZoneOffset;
    const preferredZones = [
      'Asia/Jakarta',
      'Asia/Makassar',
      'Asia/Jayapura',
    ];
    for (final name in preferredZones) {
      final loc = tz.timeZoneDatabase.locations[name];
      if (loc != null && loc.currentTimeZone.offset == offset) {
        tz.setLocalLocation(loc);
        return;
      }
    }
    for (final loc in tz.timeZoneDatabase.locations.values) {
      if (loc.currentTimeZone.offset == offset) {
        tz.setLocalLocation(loc);
        return;
      }
    }
    tz.setLocalLocation(tz.UTC);
  }

  /// Meminta izin notifikasi Android 13+. Mengembalikan `true` bila diizinkan.
  Future<bool> requestPermissions() async {
    if (!_initialized) await init();
    if (defaultTargetPlatform != TargetPlatform.android) return true;

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return true;

    final granted = await androidPlugin.requestNotificationsPermission();
    return granted ?? (await androidPlugin.areNotificationsEnabled() ?? true);
  }

  Future<bool> _hasGrantedPermissions() async {
    if (!_initialized) await init();
    if (defaultTargetPlatform != TargetPlatform.android) return true;

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return true;
    return await androidPlugin.areNotificationsEnabled() ?? false;
  }

  Future<void> _showOngoingNotification(ParkingSession session) async {
    const ongoingDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        ongoingChannelId,
        ongoingChannelName,
        channelDescription: ongoingChannelDescription,
        importance: Importance.low,
        priority: Priority.low,
        ongoing: true,
        autoCancel: false,
        onlyAlertOnce: true,
        silent: true,
        category: AndroidNotificationCategory.status,
      ),
    );

    await _plugin.show(
      id: ongoingNotificationId,
      title: buildOngoingTitle(session),
      body: buildOngoingBody(session),
      notificationDetails: ongoingDetails,
      payload: session.id,
    );
  }

  Future<void> _scheduleTimerAlerts(ParkingSession session) async {
    final endAt = session.endAt;
    if (!session.hasTimer || endAt == null) return;

    final scheduleMode = await _resolveAndroidScheduleMode();
    final now = DateTime.now();
    final note = session.note?.trim() ?? '';
    final noteSuffix = note.isNotEmpty ? ' ($note)' : '';

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    final reminderAt = endAt.subtract(Duration(minutes: session.reminderMinutes));
    if (session.reminderMinutes > 0 && reminderAt.isAfter(now)) {
      await _plugin.zonedSchedule(
        id: reminderIdFor(session.id),
        title: 'Pengingat ParkirMana',
        body:
            'Waktu parkir tinggal ${session.reminderMinutes} menit$noteSuffix. Saatnya kembali ke kendaraan.',
        scheduledDate: tz.TZDateTime.from(reminderAt, tz.local),
        notificationDetails: details,
        androidScheduleMode: scheduleMode,
        payload: session.id,
      );
    }

    if (endAt.isAfter(now)) {
      await _plugin.zonedSchedule(
        id: expiredIdFor(session.id),
        title: 'Waktu Parkir Habis',
        body:
            'Waktu parkir sudah habis$noteSuffix. Segera ambil kendaraan Anda.',
        scheduledDate: tz.TZDateTime.from(endAt, tz.local),
        notificationDetails: details,
        androidScheduleMode: scheduleMode,
        payload: session.id,
      );
    }
  }

  /// Menampilkan notifikasi status aktif di bilah atas serta menjadwalkan
  /// pengingat awal dan batas waktu untuk [session].
  /// Mengembalikan `false` bila izin notifikasi ditolak pengguna.
  Future<bool> scheduleParkingNotifications(ParkingSession session) async {
    if (!_initialized) await init();

    await cancelSessionNotifications(session.id);

    final permitted = await requestPermissions();
    if (!permitted) return false;

    await _showOngoingNotification(session);
    await _scheduleTimerAlerts(session);
    return true;
  }

  /// Menyinkronkan notifikasi status parkir aktif tanpa memunculkan dialog izin
  /// baru saat aplikasi dibuka atau ganti akun.
  Future<void> syncActiveParkingNotification(ParkingSession? session) async {
    if (session == null || !session.isActive) {
      await cancelOngoingNotification();
      return;
    }
    if (!await _hasGrantedPermissions()) return;

    await _showOngoingNotification(session);
    await _plugin.cancel(id: reminderIdFor(session.id));
    await _plugin.cancel(id: expiredIdFor(session.id));
    await _scheduleTimerAlerts(session);
  }

  Future<void> cancelOngoingNotification() async {
    if (!_initialized) await init();
    await _plugin.cancel(id: ongoingNotificationId);
  }

  Future<void> cancelSessionNotifications(String sessionId) async {
    if (!_initialized) await init();
    await _plugin.cancel(id: ongoingNotificationId);
    await _plugin.cancel(id: reminderIdFor(sessionId));
    await _plugin.cancel(id: expiredIdFor(sessionId));
  }

  Future<AndroidScheduleMode> _resolveAndroidScheduleMode() async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return AndroidScheduleMode.inexactAllowWhileIdle;
    }
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final canExact =
        await androidPlugin?.canScheduleExactNotifications() ?? false;
    return canExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
  }
}
