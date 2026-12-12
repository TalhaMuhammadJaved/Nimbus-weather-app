import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:untitled/constants/app_colors.dart';
import 'package:untitled/controllers/home_controller.dart';
import 'package:untitled/models/city_model.dart';
import 'package:untitled/models/user_model.dart';
import 'package:untitled/utils/app_model.dart';
import 'package:untitled/utils/responsive.dart';
import 'package:untitled/utils/shimmer_widgets.dart';
import 'package:untitled/views/citydetail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.user});
  final User user;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final searchController = TextEditingController();
  final AppModel appModel = AppModel();
  final ScrollController _scrollController = ScrollController();

  late final HomeController homeController = Get.isRegistered<HomeController>()
      ? Get.find<HomeController>()
      : Get.put(HomeController());

  final double _thresholdScroll = 150;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (!_scrollController.hasClients || !homeController.hasNext) return;
      if (_scrollController.position.extentAfter <= _thresholdScroll &&
          homeController.hasNext) {
        homeController.getcities();
      }
    });
    searchController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _greetingText() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _userInitials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'N';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void _clearSearchAndFilters() {
    searchController.clear();
    homeController.selectedRegionIndex.value = 0;
    homeController.clearSearch();
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPad = Responsive.horizontalPadding(context);
    final isCompact = Responsive.isCompactPhone(context);

    return Scaffold(
      backgroundColor: AppColors.homeScreenBg,
      body: SafeArea(
        child: ResponsiveCenter(
          padding: EdgeInsets.only(
            top: isCompact ? 16 : 24,
            left: horizontalPad,
            right: horizontalPad,
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _greetingText(),
                          style: GoogleFonts.dmSans(
                            fontWeight: FontWeight.w400,
                            fontSize: 14,
                            color: AppColors.loginScreenSecondaryText,
                          ),
                        ),
                        Text(
                          widget.user.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.sora(
                            fontWeight: FontWeight.w800,
                            fontSize: Responsive.scaleText(context, 24),
                            color: AppColors.loginScreenPrimaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.loginScreenIconBg,
                    child: Text(
                      _userInitials(widget.user.name),
                      style: GoogleFonts.dmSans(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                cursorColor: AppColors.loginScreenSecondaryText,
                cursorHeight: 16,
                controller: searchController,
                onChanged: homeController.onSearchChanged,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.loginScreenSecondaryText,
                  ),
                  suffixIcon: searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: AppColors.loginScreenSecondaryText,
                          ),
                          onPressed: () {
                            searchController.clear();
                            homeController.clearSearch();
                          },
                        )
                      : null,
                  hoverColor: Colors.transparent,
                  fillColor: Colors.white,
                  filled: true,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(
                      color: const Color(0xFFDCE5F7).withValues(alpha: 0.7),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(
                      color: AppColors.loginScreenIconBg,
                      width: 1.4,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  hintText: "Search cities or countries…",
                  hintStyle: GoogleFonts.dmSans(
                    fontWeight: FontWeight.w400,
                    fontSize: 15,
                    color: AppColors.loginScreenFieldHint,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Obx(() {
                final selected = homeController.selectedRegionIndex.value;
                if (homeController.isRegionLoading.value &&
                    homeController.regions.isEmpty) {
                  return SizedBox(
                    height: 56,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: NimbusShimmer(
                        child: Row(
                          children: [
                            regionChipShimmer(60),
                            regionChipShimmer(74),
                            regionChipShimmer(86),
                            regionChipShimmer(76),
                            regionChipShimmer(112),
                          ],
                        ),
                      ),
                    ),
                  );
                }
                return SizedBox(
                  height: 56,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    itemCount: homeController.regions.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, i) {
                      final isSelected = i == selected;
                      return GestureDetector(
                        onTap: () => homeController.changeRegion(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.loginScreenIconBg
                                : Colors.white,
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.loginScreenIconBg
                                  : AppColors.sideBorderColor,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              homeController.regions[i],
                              style: GoogleFonts.dmSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.loginScreenPrimaryText,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              }),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Cities",
                    style: GoogleFonts.sora(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                      color: AppColors.loginScreenPrimaryText,
                    ),
                  ),
                  GetBuilder<HomeController>(
                    builder: (c) {
                      if (c.isInitialLoading) {
                        return Text(
                          'Loading…',
                          style: GoogleFonts.dmSans(
                            fontWeight: FontWeight.w400,
                            fontSize: 13,
                            color: AppColors.loginScreenSecondaryText,
                          ),
                        );
                      }
                      if (c.errorMessage != null && c.citiesWeather.isEmpty) {
                        return Text(
                          '—',
                          style: GoogleFonts.dmSans(
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                            color: AppColors.loginScreenSecondaryText,
                          ),
                        );
                      }
                      return Obx(
                        () => Text(
                          "${homeController.citiesCount.value} results",
                          style: GoogleFonts.dmSans(
                            fontWeight: FontWeight.w400,
                            fontSize: 13,
                            color: AppColors.loginScreenSecondaryText,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: GetBuilder<HomeController>(
                  builder: (c) {
                    if (c.isInitialLoading && c.citiesWeather.isEmpty) {
                      return const HomeCitiesShimmerList();
                    }

                    if (c.errorMessage != null && c.citiesWeather.isEmpty) {
                      return _buildErrorState(c.errorMessage!);
                    }

                    if (c.citiesWeather.isEmpty) {
                      return _buildEmptyState(c.searchQuery);
                    }

                    final columns = Responsive.gridColumns(context);
                    return RefreshIndicator(
                      color: AppColors.loginScreenIconBg,
                      onRefresh: () => c.getcities(reset: true),
                      child: columns == 1
                          ? ListView.builder(
                              controller: _scrollController,
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.only(bottom: 16),
                              itemCount:
                                  c.citiesWeather.length +
                                  (c.isCitiesLoading ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index >= c.citiesWeather.length) {
                                  return const CityCardShimmerTile();
                                }
                                return _buildCityCard(c.citiesWeather[index]);
                              },
                            )
                          : GridView.builder(
                              controller: _scrollController,
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.only(bottom: 16),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columns,
                                    crossAxisSpacing: 14,
                                    mainAxisSpacing: 14,
                                    mainAxisExtent: 88,
                                  ),
                              itemCount:
                                  c.citiesWeather.length +
                                  (c.isCitiesLoading ? columns : 0),
                              itemBuilder: (context, index) {
                                if (index >= c.citiesWeather.length) {
                                  return const CityCardShimmerTile(
                                    marginBottom: 0,
                                  );
                                }
                                return _buildCityCard(
                                  c.citiesWeather[index],
                                  marginBottom: 0,
                                );
                              },
                            ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCityCard(City city, {double marginBottom = 14}) {
    final iconCode = city.weather?.condition?.icon ?? 'cloud-sun';
    final weatherEnum = appModel.getWeatherEnum(iconCode);
    final temp = city.weather?.temperatureC?.toStringAsFixed(0) ?? '--';

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: city.id == null
          ? null
          : () {
              Get.to(
                () => CitydetailScreen(cityId: city.id!, initialCity: city),
              );
            },
      child: Container(
        margin: EdgeInsets.only(bottom: marginBottom),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: appModel.getWeatherIconBg(weatherEnum),
                borderRadius: BorderRadius.circular(16),
              ),
              child: SvgPicture.asset(
                appModel.getWeatherIcon(weatherEnum),
                colorFilter: ColorFilter.mode(
                  appModel.getWeatherIconColor(weatherEnum),
                  BlendMode.srcIn,
                ),
                height: 28,
                width: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    city.name ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.sora(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: AppColors.loginScreenPrimaryText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "${city.country ?? ''} · ${city.region ?? ''}",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.dmSans(
                      fontWeight: FontWeight.w400,
                      fontSize: 13,
                      color: AppColors.loginScreenSecondaryText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              "$temp°",
              style: GoogleFonts.sora(
                fontWeight: FontWeight.w800,
                fontSize: 22,
                color: AppColors.loginScreenPrimaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String query) {
    final trimmed = query.trim();
    final message = trimmed.isNotEmpty
        ? 'Nothing matches "$trimmed". Try another name or clear the search.'
        : 'No cities match the selected filter right now.';

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: AppColors.weatherIconBlueColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.search_rounded,
                    size: 32,
                    color: AppColors.loginScreenIconBg,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'No cities found',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.sora(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.loginScreenPrimaryText,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    height: 1.5,
                    color: AppColors.loginScreenSecondaryText,
                  ),
                ),
                const SizedBox(height: 22),
                ElevatedButton.icon(
                  onPressed: _clearSearchAndFilters,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.loginScreenIconBg,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: Text(
                    'Clear search',
                    style: GoogleFonts.dmSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 44, horizontal: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: AppColors.errorBgColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.wifi_off_rounded,
                    size: 32,
                    color: AppColors.errorTextColor,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  "Can't reach Nimbus",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.sora(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.loginScreenPrimaryText,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    height: 1.5,
                    color: AppColors.loginScreenSecondaryText,
                  ),
                ),
                const SizedBox(height: 22),
                ElevatedButton.icon(
                  onPressed: homeController.retry,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.loginScreenIconBg,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(
                    'Try again',
                    style: GoogleFonts.dmSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
