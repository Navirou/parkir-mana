import 'package:get/get.dart';
import 'package:parkir_mana/app/modules/auth/login_controller.dart';
import 'package:parkir_mana/app/modules/auth/register_controller.dart';

class LoginBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LoginController>(() => LoginController());
  }
}

class RegisterBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<RegisterController>(() => RegisterController());
  }
}
