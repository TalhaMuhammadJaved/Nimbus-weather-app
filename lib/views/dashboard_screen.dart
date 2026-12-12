import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:untitled/constants/app_colors.dart';
import 'package:untitled/controllers/favorites_controller.dart';
import 'package:untitled/controllers/home_controller.dart';
import 'package:untitled/models/user_model.dart';
import 'package:untitled/views/favourites_screen.dart';
import 'package:untitled/views/home_screen.dart';
import 'package:untitled/views/profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.user});

  final User user;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final HomeController homeController = Get.put(HomeController());
  final FavoritesController favoritesController = Get.put(
    FavoritesController(),
  );
  int currIndex = 0;
  final List<Widget> _screens = [];

  @override
  void initState() {
    _screens.addAll([
      HomeScreen(user: widget.user),
      const FavouritesScreen(),
      ProfileScreen(user: widget.user),
    ]);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    return Scaffold(
      backgroundColor: AppColors.homeScreenBg,
      body: isWide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: currIndex,
                  onDestinationSelected: (val) =>
                      setState(() => currIndex = val),
                  backgroundColor: Colors.white,
                  indicatorColor: AppColors.weatherIconBlueColor,
                  selectedIconTheme: const IconThemeData(
                    color: AppColors.loginScreenIconBg,
                  ),
                  unselectedIconTheme: const IconThemeData(
                    color: AppColors.loginScreenSecondaryText,
                  ),
                  selectedLabelTextStyle: GoogleFonts.dmSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.loginScreenIconBg,
                  ),
                  unselectedLabelTextStyle: GoogleFonts.dmSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.loginScreenSecondaryText,
                  ),
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.explore_outlined),
                      selectedIcon: Icon(Icons.explore),
                      label: Text('Explore'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.favorite_border_outlined),
                      selectedIcon: Icon(Icons.favorite),
                      label: Text('Favorites'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.person_outline_rounded),
                      selectedIcon: Icon(Icons.person_rounded),
                      label: Text('Profile'),
                    ),
                  ],
                ),
                const VerticalDivider(
                  width: 1,
                  color: AppColors.fieldBorderColor,
                ),
                Expanded(
                  child: IndexedStack(index: currIndex, children: _screens),
                ),
              ],
            )
          : IndexedStack(index: currIndex, children: _screens),
      bottomNavigationBar: isWide
          ? null
          : Container(
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.fieldBorderColor),
                ),
              ),
              child: BottomNavigationBar(
                currentIndex: currIndex,
                backgroundColor: Colors.white,
                elevation: 0,
                type: BottomNavigationBarType.fixed,
                selectedItemColor: AppColors.loginScreenIconBg,
                unselectedItemColor: AppColors.loginScreenSecondaryText,
                selectedLabelStyle: GoogleFonts.dmSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
                unselectedLabelStyle: GoogleFonts.dmSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                onTap: (val) {
                  setState(() {
                    currIndex = val;
                  });
                },
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.explore_outlined),
                    activeIcon: Icon(Icons.explore),
                    label: "Explore",
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.favorite_border_outlined),
                    activeIcon: Icon(Icons.favorite),
                    label: "Favorites",
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.person_outline_rounded),
                    activeIcon: Icon(Icons.person_rounded),
                    label: "Profile",
                  ),
                ],
              ),
            ),
    );
  }
}
