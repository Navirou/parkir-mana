import 'dart:async';

import 'package:get/get.dart';
import 'package:parkir_mana/app/modules/history/history_controller.dart';
import 'package:parkir_mana/app/modules/home/home_controller.dart';
import 'package:parkir_mana/app/modules/settings/settings_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController());
    Get.lazyPut<HistoryController>(
      () => HistoryController(
        onHistoryMutated: () {
          if (Get.isRegistered<HomeController>()) {
            Get.find<HomeController>().syncHistoryFromStorage();
          }
          if (Get.isRegistered<SettingsController>()) {
            unawaited(Get.find<SettingsController>().refreshStorageSummary());
          }
        },
      ),
    );
    Get.lazyPut<SettingsController>(
      () => SettingsController(
        onSettingsChanged: (updated) {
          if (Get.isRegistered<HomeController>()) {
            Get.find<HomeController>().syncSettings(updated);
          }
        },
      ),
    );
  }
}
