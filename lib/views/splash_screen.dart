import 'package:flutter/material.dart';
import 'package:get/get.dart' hide Response;
import 'package:google_fonts/google_fonts.dart';
import 'package:untitled/constants/api.dart';
import 'package:untitled/constants/routes.dart';
import 'package:untitled/controllers/api_controller.dart';
import 'package:untitled/models/user_model.dart';
import 'package:untitled/utils/responsive.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool isLoading = true;
  String? errorMsg;
  User? loggedInUser;

  ApiController apiController = ApiController();

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, checkForUser);
  }

  void checkForUser() async {
    setState(() {
      isLoading = true;
      errorMsg = null;
    });
    final response = await apiController.get(
      url: ApiEndpoints.me,
      isSecured: true,
      handleUnauthorized: false,
    );
    if (!mounted) return;
    int statusCode = response.$1;

    if (statusCode == 201 || statusCode == 200) {
      Response apiResponse = userFromJson(response.$2);
      loggedInUser = apiResponse.user;
      Get.offAllNamed(AppRoutes.bottomNavRoute, arguments: loggedInUser);
    } else if (statusCode == 707) {
      setState(() {
        isLoading = false;
        errorMsg = "NO INTERNET! PLEASE CHECK YOUR INTERNET CONNECTION";
      });
      return;
    } else {
      Get.offNamed(AppRoutes.login);
    }
    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1B3A),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: Responsive.horizontalPadding(context),
              vertical: 24,
            ),
            child: ResponsiveCenter(
              maxWidth: 420,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Nimbus",
                    style: GoogleFonts.sora(
                      fontSize: Responsive.scaleText(context, 44),
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Weather & city guide",
                    style: GoogleFonts.dmSans(
                      fontSize: 16,
                      color: const Color(0xFF9FB4DD),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    errorMsg ?? "Checking your session…",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.dmMono(
                      fontSize: 13,
                      color: const Color(0xFF9FB4DD),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (isLoading)
                    const SizedBox(
                      width: 44,
                      height: 44,
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  if (errorMsg != null) ...[
                    const SizedBox(height: 8),
                    InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: checkForUser,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          "RETRY",
                          style: GoogleFonts.dmSans(
                            fontSize: 15,
                            color: const Color(0xFF0B1B3A),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
