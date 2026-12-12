import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart' hide Response;
import 'package:google_fonts/google_fonts.dart';
import 'package:untitled/constants/api.dart';
import 'package:untitled/constants/app_assets.dart';
import 'package:untitled/constants/app_colors.dart';
import 'package:untitled/constants/routes.dart';
import 'package:untitled/controllers/api_controller.dart';
import 'package:untitled/controllers/auth_controller.dart';
import 'package:untitled/models/user_model.dart';
import 'package:untitled/utils/responsive.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  String? errorMsg;
  ApiController apiController = ApiController();
  User? loggedInUser;

  final AuthController authController = Get.put(AuthController());

  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void login() async {
    if (isLoading) return;

    final validationError = emailController.text.trim().isEmpty
        ? "Email is required"
        : passwordController.text.trim().isEmpty
        ? "Password is required"
        : null;

    if (validationError != null) {
      setState(() {
        errorMsg = validationError;
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMsg = null;
    });

    Map<String, dynamic> body = {
      "email": emailController.text.trim(),
      "password": passwordController.text,
    };
    final response = await apiController.post(
      url: ApiEndpoints.login,
      body: body,
      isLogin: true,
    );
    if (!mounted) return;
    int statusCode = response.$1;

    if (statusCode == 201 || statusCode == 200) {
      Response apiResponse = userFromJson(response.$2);
      loggedInUser = apiResponse.user;
      Get.offAllNamed(AppRoutes.bottomNavRoute, arguments: loggedInUser);
    } else {
      String msg = "Email or password is incorrect.";
      try {
        final decoded = jsonDecode(response.$2);
        if (decoded['error']?['message'] != null) {
          msg = decoded['error']['message'].toString();
        }
      } catch (_) {
        if (statusCode == 707) {
          msg = "No internet connection. Please check your network.";
        }
      }
      errorMsg = msg;
    }
    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPad = Responsive.horizontalPadding(context);
    final isCompact = Responsive.isCompactPhone(context);

    return Scaffold(
      backgroundColor: AppColors.loginScreenBg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPad,
                vertical: isCompact ? 20 : 32,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      constraints.maxHeight - (isCompact ? 40 : 64),
                ),
                child: IntrinsicHeight(
                  child: ResponsiveCenter(
                    maxWidth: 460,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2F6BFF),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: SvgPicture.asset(AppAssets.svgSunIcon),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          "Welcome back",
                          style: GoogleFonts.sora(
                            fontWeight: FontWeight.w800,
                            fontSize: Responsive.scaleText(context, 28),
                            color: const Color(0xFF0B1B3A),
                          ),
                        ),
                        Text(
                          "Log in to see weather for the cities you care about.",
                          style: GoogleFonts.dmSans(
                            fontWeight: FontWeight.w400,
                            fontSize: 15,
                            color: const Color(0xFF5A6B8C),
                          ),
                        ),
                        const SizedBox(height: 28),
                        if (errorMsg != null) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEE4E2),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.error_outline_rounded,
                                  size: 18,
                                  color: Color(0xFFD92D20),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    errorMsg!,
                                    style: GoogleFonts.dmSans(
                                      color: const Color(0xFFD92D20),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                        Text(
                          "Email",
                          style: GoogleFonts.dmSans(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: const Color(0xFF5A6B8C),
                            height: 2,
                          ),
                        ),
                        TextField(
                          cursorColor: const Color(0xFF5A6B8C),
                          cursorHeight: 16,
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            hoverColor: Colors.transparent,
                            fillColor: Colors.white,
                            filled: true,
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: const Color(
                                  0xFFDCE5F7,
                                ).withValues(alpha: 0.5),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: Color(0xFFDCE5F7),
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            hintText: "you@example.com",
                            hintStyle: GoogleFonts.dmSans(
                              fontWeight: FontWeight.w400,
                              fontSize: 16,
                              color: const Color(0xFF5A6B8C),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "Password",
                          style: GoogleFonts.dmSans(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: const Color(0xFF5A6B8C),
                            height: 2,
                          ),
                        ),
                        Obx(() {
                          return TextField(
                            obscureText: authController.hidePassword.value,
                            controller: passwordController,
                            cursorColor: const Color(0xff5A6B8C),
                            cursorHeight: 16,
                            decoration: InputDecoration(
                              suffixIcon: IconButton(
                                icon: Icon(
                                  authController.hidePassword.value
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                ),
                                onPressed: authController.obscurePass,
                              ),
                              suffixIconColor: const Color(0xff5A6B8C),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(
                                  color: const Color(
                                    0xFFDCE5F7,
                                  ).withValues(alpha: 0.5),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                  color: Color(0xFFDCE5F7),
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              hoverColor: Colors.transparent,
                              fillColor: Colors.white,
                              filled: true,
                              hintText: "Enter your password",
                              hintStyle: GoogleFonts.dmSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFF7C8AAB),
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF3CC),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            "Demo account: demo@nimbus.app / demo1234",
                            style: GoogleFonts.dmMono(
                              color: const Color(0xFFB54708),
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: isLoading ? null : login,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2F6BFF),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (isLoading) ...[
                                  const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                ],
                                Text(
                                  isLoading ? "Logging in" : "Log in",
                                  style: GoogleFonts.dmSans(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Spacer(),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "New to Nimbus?",
                              style: GoogleFonts.dmSans(
                                color: const Color(0xFF5A6B8C),
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            const SizedBox(width: 6),
                            InkWell(
                              onTap: () {
                                Get.toNamed(AppRoutes.register);
                              },
                              child: Text(
                                "Create account",
                                style: GoogleFonts.dmSans(
                                  color: const Color(0xFF2F6BFF),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
