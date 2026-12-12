import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:untitled/constants/app_colors.dart';
import 'package:untitled/controllers/city_detail_controller.dart';
import 'package:untitled/controllers/favorites_controller.dart';
import 'package:untitled/models/city_model.dart';
import 'package:untitled/models/forecast_model.dart';
import 'package:untitled/models/place_model.dart';
import 'package:untitled/models/weather_model.dart';
import 'package:untitled/utils/app_model.dart';
import 'package:untitled/utils/responsive.dart';
import 'package:untitled/utils/shimmer_widgets.dart';
import 'package:untitled/views/favorite_sheets.dart';

class CitydetailScreen extends StatefulWidget {
  const CitydetailScreen({super.key, this.cityId, this.initialCity});

  final String? cityId;
  final City? initialCity;

  @override
  State<CitydetailScreen> createState() => _CitydetailScreenState();
}

class _CitydetailScreenState extends State<CitydetailScreen> {
  late final String _resolvedCityId;
  late final City? _initialCity;
  late final CityDetailController _detailController;
  late final FavoritesController _favoritesController;
  final AppModel _appModel = AppModel();

  @override
  void initState() {
    super.initState();
    final arg = Get.arguments;
    if (widget.cityId != null) {
      _resolvedCityId = widget.cityId!;
      _initialCity = widget.initialCity;
    } else if (arg is City) {
      _resolvedCityId = arg.id ?? 'karachi';
      _initialCity = arg;
    } else if (arg is String && arg.isNotEmpty) {
      _resolvedCityId = arg;
      _initialCity = widget.initialCity;
    } else {
      _resolvedCityId = 'karachi';
      _initialCity = widget.initialCity;
    }

    _detailController = Get.put(
      CityDetailController(cityId: _resolvedCityId, initialCity: _initialCity),
      tag: _resolvedCityId,
    );
    _favoritesController = Get.isRegistered<FavoritesController>()
        ? Get.find<FavoritesController>()
        : Get.put(FavoritesController());
  }

  @override
  void dispose() {
    if (Get.isRegistered<CityDetailController>(tag: _resolvedCityId)) {
      Get.delete<CityDetailController>(tag: _resolvedCityId);
    }
    super.dispose();
  }

  Future<void> _onHeartPressed(City city) async {
    final existing = _favoritesController.findByCityId(city.id);
    if (existing != null) {
      await showDeleteFavoriteDialog(context, favorite: existing);
    } else {
      await showFavoriteNoteSheet(
        context,
        initialCity: City(
          id: city.id,
          name: city.name,
          country: city.country,
          region: city.region,
          weather: _detailController.weather ?? city.weather,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPad = Responsive.horizontalPadding(context);
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    return Scaffold(
      backgroundColor: AppColors.homeScreenBg,
      body: SafeArea(
        child: ResponsiveCenter(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPad,
            vertical: 16,
          ),
          child: Column(
            children: [
              _buildTopBar(),
              const SizedBox(height: 16),
              Expanded(
                child: Obx(() {
                  if (_detailController.isLoading.value) {
                    return CityDetailShimmerView(
                      cityName: _detailController.city?.name ?? _initialCity?.name,
                    );
                  }

                  if (_detailController.errorMessage.value != null) {
                    return _buildErrorState(
                      _detailController.errorMessage.value!,
                    );
                  }

                  final city = _detailController.city ?? _initialCity;
                  final weather = _detailController.weather;
                  if (city == null || weather == null) {
                    return _buildErrorState('Weather details unavailable.');
                  }

                  return RefreshIndicator(
                    color: AppColors.loginScreenIconBg,
                    onRefresh: _detailController.loadDetails,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 24),
                      child: isWide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 5,
                                  child: Column(
                                    children: [
                                      _buildHeroCard(city, weather),
                                      const SizedBox(height: 16),
                                      _buildStatsRow(weather),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Expanded(
                                  flex: 5,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildForecastCard(
                                        _detailController.forecast,
                                      ),
                                      const SizedBox(height: 20),
                                      _buildPlacesSection(
                                        _detailController.places,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildHeroCard(city, weather),
                                const SizedBox(height: 16),
                                _buildStatsRow(weather),
                                const SizedBox(height: 16),
                                _buildForecastCard(_detailController.forecast),
                                const SizedBox(height: 20),
                                _buildPlacesSection(_detailController.places),
                              ],
                            ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _circleActionButton(
          icon: Icons.arrow_back_rounded,
          color: AppColors.loginScreenPrimaryText,
          onTap: () => Get.back(),
        ),
        Obx(() {
          final city = _detailController.city ?? _initialCity;
          final isFavorited =
              city?.id != null &&
              _favoritesController.findByCityId(city!.id) != null;
          final isLoading = _detailController.isLoading.value;

          return _circleActionButton(
            icon: isFavorited
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            color: isFavorited
                ? AppColors.deleteButtonColor
                : AppColors.loginScreenPrimaryText,
            onTap: isLoading || city == null ? null : () => _onHeartPressed(city),
          );
        }),
      ],
    );
  }

  Widget _circleActionButton({
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 0,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.sideBorderColor.withValues(alpha: 0.7),
            ),
          ),
          child: Icon(icon, size: 21, color: color),
        ),
      ),
    );
  }

  Widget _buildHeroCard(City city, Weather weather) {
    final iconCode = weather.condition?.icon ?? 'cloud-sun';
    final weatherEnum = _appModel.getWeatherEnum(iconCode);
    final temp = weather.temperatureC?.toStringAsFixed(0) ?? '--';
    final feelsLike = weather.feelsLikeC?.toStringAsFixed(0) ?? temp;
    final conditionLabel = weather.condition?.label ?? 'Clear';
    final locationParts = [
      if (city.country != null && city.country!.isNotEmpty) city.country!,
      if (city.region != null && city.region!.isNotEmpty) city.region!,
    ].join(' · ');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.heroGradientStart, AppColors.heroGradientEnd],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.loginScreenIconBg.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: Colors.white70,
                size: 16,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  locationParts,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.dmSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            city.name ?? '',
            style: GoogleFonts.sora(
              fontSize: Responsive.scaleText(context, 28),
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '$temp°',
                style: GoogleFonts.sora(
                  fontSize: Responsive.scaleText(context, 54),
                  fontWeight: FontWeight.w800,
                  height: 1.0,
                  color: Colors.white,
                ),
              ),
              SvgPicture.asset(
                _appModel.getWeatherIcon(weatherEnum),
                width: 58,
                height: 58,
                colorFilter: const ColorFilter.mode(
                  Colors.white,
                  BlendMode.srcIn,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            '$conditionLabel · Feels like $feelsLike°',
            style: GoogleFonts.dmSans(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.white.withValues(alpha: 0.92),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(Weather weather) {
    final humidity = weather.humidity != null ? '${weather.humidity}%' : '--';
    final wind = weather.windKph != null
        ? '${weather.windKph!.toStringAsFixed(0)} km/h'
        : '--';
    final uv = weather.uvIndex != null ? '${weather.uvIndex}' : '--';

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.water_drop_outlined,
            iconColor: AppColors.loginScreenIconBg,
            label: 'Humidity',
            value: humidity,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            icon: Icons.air_rounded,
            iconColor: AppColors.loginScreenIconBg,
            label: 'Wind',
            value: wind,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            icon: Icons.wb_sunny_outlined,
            iconColor: AppColors.loginScreenIconBg,
            label: 'UV index',
            value: uv,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: iconColor),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.dmSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.loginScreenSecondaryText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.sora(
              fontSize: Responsive.scaleText(context, 17),
              fontWeight: FontWeight.w800,
              color: AppColors.loginScreenPrimaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForecastCard(List<ForecastDay> forecast) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '5-day forecast',
            style: GoogleFonts.sora(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.loginScreenPrimaryText,
            ),
          ),
          const SizedBox(height: 16),
          if (forecast.isEmpty)
            Text(
              'Forecast data unavailable.',
              style: GoogleFonts.dmSans(
                fontSize: 13,
                color: AppColors.loginScreenSecondaryText,
              ),
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: forecast.take(5).map((day) {
                final iconCode = day.condition?.icon ?? 'cloud-sun';
                final weatherEnum = _appModel.getWeatherEnum(iconCode);
                final high = day.highC?.toStringAsFixed(0) ?? '--';
                return Expanded(
                  child: Column(
                    children: [
                      Text(
                        day.weekday ?? '',
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.loginScreenSecondaryText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SvgPicture.asset(
                        _appModel.getWeatherIcon(weatherEnum),
                        width: 24,
                        height: 24,
                        colorFilter: ColorFilter.mode(
                          _appModel.getWeatherIconColor(weatherEnum),
                          BlendMode.srcIn,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '$high°',
                        style: GoogleFonts.sora(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.loginScreenPrimaryText,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildPlacesSection(List<Place> places) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Things to do',
          style: GoogleFonts.sora(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.loginScreenPrimaryText,
          ),
        ),
        const SizedBox(height: 12),
        if (places.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              'No places listed for this city yet.',
              style: GoogleFonts.dmSans(
                fontSize: 14,
                color: AppColors.loginScreenSecondaryText,
              ),
            ),
          )
        else
          ...places.map((place) {
            final typeLabel = _formatPlaceType(place.type);
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.weatherIconBlueColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _placeIcon(place.type),
                      size: 20,
                      color: AppColors.loginScreenIconBg,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      place.name ?? '',
                      style: GoogleFonts.sora(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.loginScreenPrimaryText,
                      ),
                    ),
                  ),
                  if (typeLabel.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Text(
                      typeLabel,
                      style: GoogleFonts.dmSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.loginScreenSecondaryText,
                      ),
                    ),
                  ],
                ],
              ),
            );
          }),
      ],
    );
  }

  IconData _placeIcon(String? type) {
    switch ((type ?? '').toLowerCase()) {
      case 'beach':
        return Icons.beach_access_rounded;
      case 'museum':
        return Icons.museum_outlined;
      case 'landmark':
        return Icons.account_balance_outlined;
      case 'park':
        return Icons.park_outlined;
      case 'market':
        return Icons.storefront_outlined;
      default:
        return Icons.place_outlined;
    }
  }

  String _formatPlaceType(String? type) {
    if (type == null || type.trim().isEmpty) return '';
    final clean = type.trim();
    return clean[0].toUpperCase() + clean.substring(1).toLowerCase();
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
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
              onPressed: _detailController.loadDetails,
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
    );
  }
}
