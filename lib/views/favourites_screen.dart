import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:untitled/constants/app_colors.dart';
import 'package:untitled/controllers/favorites_controller.dart';
import 'package:untitled/models/favorite_model.dart';
import 'package:untitled/utils/app_model.dart';
import 'package:untitled/utils/responsive.dart';
import 'package:untitled/utils/shimmer_widgets.dart';
import 'package:untitled/views/citydetail_screen.dart';
import 'package:untitled/views/favorite_sheets.dart';

class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  late final FavoritesController _favoritesController =
      Get.isRegistered<FavoritesController>()
      ? Get.find<FavoritesController>()
      : Get.put(FavoritesController());

  final AppModel _appModel = AppModel();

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Favorites',
                        style: GoogleFonts.sora(
                          fontSize: Responsive.scaleText(context, 26),
                          fontWeight: FontWeight.w800,
                          color: AppColors.loginScreenPrimaryText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Obx(() {
                        if (_favoritesController.isLoading.value &&
                            _favoritesController.favorites.isEmpty) {
                          return Text(
                            'Loading saved cities…',
                            style: GoogleFonts.dmSans(
                              fontSize: 13,
                              color: AppColors.loginScreenSecondaryText,
                            ),
                          );
                        }
                        final count = _favoritesController.favorites.length;
                        final label = count == 1 ? 'saved city' : 'saved cities';
                        return Text(
                          '$count $label',
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            color: AppColors.loginScreenSecondaryText,
                          ),
                        );
                      }),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: () => showFavoriteNoteSheet(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.loginScreenIconBg,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(
                      'Add',
                      style: GoogleFonts.dmSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: Obx(() {
                  if (_favoritesController.isLoading.value &&
                      _favoritesController.favorites.isEmpty) {
                    return const FavoritesShimmerList();
                  }

                  if (_favoritesController.errorMessage.value != null &&
                      _favoritesController.favorites.isEmpty) {
                    return _buildErrorState(
                      _favoritesController.errorMessage.value!,
                    );
                  }

                  if (_favoritesController.favorites.isEmpty) {
                    return _buildEmptyState();
                  }

                  final items = _favoritesController.favorites;
                  final columns = Responsive.gridColumns(context);

                  return RefreshIndicator(
                    color: AppColors.loginScreenIconBg,
                    onRefresh: _favoritesController.fetchFavorites,
                    child: columns == 1
                        ? ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.only(bottom: 16),
                            itemCount: items.length,
                            itemBuilder: (context, index) =>
                                _buildFavoriteCard(items[index]),
                          )
                        : GridView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.only(bottom: 16),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  crossAxisSpacing: 14,
                                  mainAxisSpacing: 14,
                                  mainAxisExtent: 92,
                                ),
                            itemCount: items.length,
                            itemBuilder: (context, index) => _buildFavoriteCard(
                              items[index],
                              marginBottom: 0,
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

  Widget _buildFavoriteCard(FavoriteItem item, {double marginBottom = 14}) {
    final city = item.city;
    final iconCode = city.weather?.condition?.icon ?? 'cloud-sun';
    final weatherEnum = _appModel.getWeatherEnum(iconCode);
    final temp = city.weather?.temperatureC?.toStringAsFixed(0) ?? '--';
    final note = item.note?.trim() ?? '';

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
                color: _appModel.getWeatherIconBg(weatherEnum),
                borderRadius: BorderRadius.circular(16),
              ),
              child: SvgPicture.asset(
                _appModel.getWeatherIcon(weatherEnum),
                width: 26,
                height: 26,
                colorFilter: ColorFilter.mode(
                  _appModel.getWeatherIconColor(weatherEnum),
                  BlendMode.srcIn,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${city.name ?? ''}  $temp°',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.sora(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.loginScreenPrimaryText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (note.isNotEmpty)
                    Row(
                      children: [
                        const Icon(
                          Icons.edit_outlined,
                          size: 13,
                          color: AppColors.loginScreenSecondaryText,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '"$note"',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.dmSans(
                              fontSize: 13,
                              color: AppColors.loginScreenSecondaryText,
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    Text(
                      city.country ?? 'No note added',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        color: AppColors.loginScreenSecondaryText,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _cardActionButton(
              icon: Icons.edit_outlined,
              bgColor: AppColors.weatherIconBlueColor,
              iconColor: AppColors.loginScreenIconBg,
              tooltip: 'Edit note',
              onTap: () => showFavoriteNoteSheet(context, editingFavorite: item),
            ),
            const SizedBox(width: 8),
            _cardActionButton(
              icon: Icons.delete_outline_rounded,
              bgColor: AppColors.errorBgColor,
              iconColor: AppColors.deleteButtonColor,
              tooltip: 'Remove favorite',
              onTap: () => showDeleteFavoriteDialog(context, favorite: item),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardActionButton({
    required IconData icon,
    required Color bgColor,
    required Color iconColor,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: bgColor,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(icon, size: 17, color: iconColor),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: AppColors.weatherIconBlueColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.favorite_border_rounded,
                    size: 32,
                    color: AppColors.loginScreenIconBg,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'No saved cities yet',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.sora(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.loginScreenPrimaryText,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Save cities you care about and add personal travel notes.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    height: 1.5,
                    color: AppColors.loginScreenSecondaryText,
                  ),
                ),
                const SizedBox(height: 22),
                ElevatedButton.icon(
                  onPressed: () => showFavoriteNoteSheet(context),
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
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(
                    'Add a city',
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
            padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
            child: Column(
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
                  onPressed: _favoritesController.fetchFavorites,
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
