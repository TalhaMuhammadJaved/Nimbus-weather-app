import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:untitled/constants/app_colors.dart';
import 'package:untitled/constants/routes.dart';
import 'package:untitled/controllers/auth_controller.dart';
import 'package:untitled/models/user_model.dart';
import 'package:untitled/views/citydetail_screen.dart';
import 'package:untitled/views/dashboard_screen.dart';
import 'package:untitled/views/login.dart';
import 'package:untitled/views/session_expired_screen.dart';
import 'package:untitled/views/signup.dart';
import 'package:untitled/views/splash_screen.dart';

void main() {
  Get.put(AuthController());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.homeScreenBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.loginScreenIconBg,
          surface: AppColors.homeScreenBg,
        ),
      ),
      initialRoute: AppRoutes.splash,
      getPages: [
        GetPage(name: AppRoutes.splash, page: () => const SplashScreen()),
        GetPage(name: AppRoutes.login, page: () => const LoginScreen()),
        GetPage(name: AppRoutes.register, page: () => const SignupScreen()),
        GetPage(
          name: AppRoutes.cityDetail,
          page: () => const CitydetailScreen(),
        ),
        GetPage(
          name: AppRoutes.sessionExpired,
          page: () => const SessionExpiredScreen(),
        ),
        GetPage(
          name: AppRoutes.bottomNavRoute,
          page: () {
            final arguments = Get.arguments;
            if (arguments is! User) {
              return const SplashScreen();
            }
            return DashboardScreen(user: arguments);
          },
        ),
      ],
    );
  }
}
