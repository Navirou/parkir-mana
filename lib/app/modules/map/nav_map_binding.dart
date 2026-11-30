import 'package:get/get.dart';
import 'package:parkir_mana/app/modules/map/nav_map_controller.dart';

class NavMapBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NavMapController>(NavMapController.new);
  }
}
