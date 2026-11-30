import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:parkir_mana/app/bindings/initial_binding.dart';
import 'package:parkir_mana/app/data/services/auth_service.dart';
import 'package:parkir_mana/app/data/services/notification_service.dart';
import 'package:parkir_mana/app/data/services/storage_service.dart';
import 'package:parkir_mana/app/routes/app_pages.dart';
import 'package:parkir_mana/app/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await Get.putAsync<StorageService>(
    () => StorageService().init(),
    permanent: true,
  );
  await Get.putAsync<AuthService>(
    () => AuthService().init(),
    permanent: true,
  );
  await Get.putAsync<NotificationService>(
    () => NotificationService().init(),
    permanent: true,
  );
  final settings = storage.getSettings();

  runApp(ParkirManaApp(isDarkMode: settings.isDarkMode));
}

class ParkirManaApp extends StatelessWidget {
  const ParkirManaApp({super.key, required this.isDarkMode});

  final bool isDarkMode;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'ParkirMana',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      initialBinding: InitialBinding(),
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
    );
  }
}
