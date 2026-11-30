import 'package:get/get.dart';
import 'package:parkir_mana/app/modules/save_parking/save_parking_controller.dart';

class SaveParkingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SaveParkingController>(() => SaveParkingController());
  }
}
