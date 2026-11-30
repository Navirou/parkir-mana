import 'package:get/get.dart';
import 'package:parkir_mana/app/modules/home/home_binding.dart';
import 'package:parkir_mana/app/modules/home/home_view.dart';
import 'package:parkir_mana/app/modules/map/nav_map_binding.dart';
import 'package:parkir_mana/app/modules/map/nav_map_view.dart';
import 'package:parkir_mana/app/modules/photo_viewer/photo_viewer_view.dart';
import 'package:parkir_mana/app/modules/save_parking/save_parking_binding.dart';
import 'package:parkir_mana/app/modules/save_parking/save_parking_view.dart';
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
  ];
}
