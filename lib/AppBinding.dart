import 'package:get/get.dart';
import 'package:tax_app/core/controllers/app_controller.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AppController>(() => AppController(), fenix: true);
  }
}
