import 'package:get/get.dart';

class AuthController extends GetxController {
  RxBool hidePassword = true.obs;

  void obscurePass() {
    hidePassword.value = !hidePassword.value;
  }
}
