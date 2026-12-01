import 'package:get/get.dart';
import 'package:parkir_mana/app/modules/auth/auth_binding.dart';
import 'package:parkir_mana/app/modules/auth/login_view.dart';
import 'package:parkir_mana/app/modules/auth/register_view.dart';
import 'package:parkir_mana/app/modules/history/history_binding.dart';
import 'package:parkir_mana/app/modules/history/history_detail_view.dart';
import 'package:parkir_mana/app/modules/history/history_view.dart';
import 'package:parkir_mana/app/modules/home/home_binding.dart';
import 'package:parkir_mana/app/modules/home/home_view.dart';
import 'package:parkir_mana/app/modules/map/nav_map_binding.dart';
import 'package:parkir_mana/app/modules/map/nav_map_view.dart';
import 'package:parkir_mana/app/modules/photo_viewer/photo_viewer_view.dart';
import 'package:parkir_mana/app/modules/profile/profile_binding.dart';
import 'package:parkir_mana/app/modules/profile/profile_view.dart';
import 'package:parkir_mana/app/modules/save_parking/save_parking_binding.dart';
import 'package:parkir_mana/app/modules/save_parking/save_parking_view.dart';
import 'package:parkir_mana/app/modules/settings/settings_binding.dart';
import 'package:parkir_mana/app/modules/settings/settings_view.dart';
import 'package:parkir_mana/app/modules/splash/splash_binding.dart';
import 'package:parkir_mana/app/modules/splash/splash_view.dart';
import 'package:parkir_mana/app/routes/app_routes.dart';

class AppPages {
  AppPages._();

  static const initial = AppRoutes.splash;

  static final routes = <GetPage<dynamic>>[
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterView(),
      binding: RegisterBinding(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.save,
      page: () => const SaveParkingView(),
      binding: SaveParkingBinding(),
    ),
    GetPage(
      name: AppRoutes.map,
      page: () => const NavMapView(),
      binding: NavMapBinding(),
    ),
    GetPage(
      name: AppRoutes.photo,
      page: () => const PhotoViewerView(),
    ),
    GetPage(
      name: AppRoutes.history,
      page: () => const HistoryView(),
      binding: HistoryBinding(),
    ),
    GetPage(
      name: AppRoutes.historyDetail,
      page: () => const HistoryDetailView(),
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfileView(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsView(),
      binding: SettingsBinding(),
    ),
  ];
}
