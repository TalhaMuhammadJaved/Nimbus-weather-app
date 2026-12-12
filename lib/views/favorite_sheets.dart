import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:untitled/constants/app_colors.dart';
import 'package:untitled/controllers/favorites_controller.dart';
import 'package:untitled/models/city_model.dart';
import 'package:untitled/models/favorite_model.dart';
import 'package:untitled/utils/app_model.dart';

Future<bool?> showFavoriteNoteSheet(
  BuildContext context, {
  City? initialCity,
  FavoriteItem? editingFavorite,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _FavoriteNoteSheet(
      initialCity: initialCity,
      editingFavorite: editingFavorite,
    ),
  );
}

Future<bool?> showDeleteFavoriteDialog(
  BuildContext context, {
  required FavoriteItem favorite,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => _DeleteFavoriteDialog(favorite: favorite),
  );
}

class _FavoriteNoteSheet extends StatefulWidget {
  const _FavoriteNoteSheet({this.initialCity, this.editingFavorite});

  final City? initialCity;
  final FavoriteItem? editingFavorite;

  @override
  State<_FavoriteNoteSheet> createState() => _FavoriteNoteSheetState();
}

class _FavoriteNoteSheetState extends State<_FavoriteNoteSheet> {
  static const int _maxNoteLength = 120;

  final FavoritesController _favoritesController =
      Get.isRegistered<FavoritesController>()
      ? Get.find<FavoritesController>()
      : Get.put(FavoritesController());

  final AppModel _appModel = AppModel();
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _citySearchController = TextEditingController();

  City? _selectedCity;
  bool _isPickerLoading = false;
  List<City> _pickerCities = [];
  String? _fieldError;
  String? _generalError;

  bool get _isEditing => widget.editingFavorite != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _selectedCity = widget.editingFavorite!.city;
      _noteController.text = widget.editingFavorite!.note ?? '';
    } else if (widget.initialCity != null) {
      _selectedCity = widget.initialCity;
    } else {
      _loadPickerCities();
    }
    _noteController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _noteController.dispose();
    _citySearchController.dispose();
    super.dispose();
  }

  Future<void> _loadPickerCities([String? query]) async {
    setState(() => _isPickerLoading = true);
    final cities = await _favoritesController.fetchCitiesForPicker(
      search: query,
    );
    if (!mounted) return;
    setState(() {
      _pickerCities = cities;
      _isPickerLoading = false;
    });
  }

  Future<void> _submit() async {
    if (_favoritesController.isSaving.value) return;

    if (!_isEditing && (_selectedCity == null || _selectedCity!.id == null)) {
      setState(() {
        _generalError = 'Please choose a city first.';
      });
      return;
    }

    final noteText = _noteController.text.trim();
    if (noteText.length > _maxNoteLength) {
      setState(() {
        _fieldError = 'Note must be $_maxNoteLength characters or fewer.';
      });
      return;
    }

    setState(() {
      _fieldError = null;
      _generalError = null;
    });

    final result = _isEditing
        ? await _favoritesController.updateFavoriteNote(
            favoriteId: widget.editingFavorite!.id,
            note: noteText,
          )
        : await _favoritesController.addFavorite(
            cityId: _selectedCity!.id!,
            note: noteText,
          );

    if (!mounted) return;

    if (result.$1) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _generalError = result.$2;
        _fieldError = result.$3;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxWidth = MediaQuery.sizeOf(context).width >= 600
        ? 520.0
        : double.infinity;

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.fromLTRB(24, 12, 24, 24 + bottomInset),
          child: SingleChildScrollView(
            child: Obx(() {
              final isSaving = _favoritesController.isSaving.value;
              final noteLen = _noteController.text.length;
              final isOverLimit = noteLen > _maxNoteLength;

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD0D9EA),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    _isEditing ? 'Edit favorite note' : 'Save to favorites',
                    style: GoogleFonts.sora(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.loginScreenPrimaryText,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_selectedCity != null)
                    _buildSelectedCityCard(isSaving)
                  else
                    _buildCityPickerSection(isSaving),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Note (optional)',
                        style: GoogleFonts.dmSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.loginScreenSecondaryText,
                        ),
                      ),
                      Text(
                        '$noteLen/$_maxNoteLength',
                        style: GoogleFonts.dmMono(
                          fontSize: 12,
                          color: isOverLimit
                              ? AppColors.errorTextColor
                              : AppColors.loginScreenSecondaryText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _noteController,
                    enabled: !isSaving,
                    maxLength: 140,
                    maxLines: 2,
                    minLines: 1,
                    cursorColor: AppColors.loginScreenSecondaryText,
                    decoration: InputDecoration(
                      counterText: '',
                      hintText: 'e.g. Honeymoon trip',
                      hintStyle: GoogleFonts.dmSans(
                        fontSize: 15,
                        color: AppColors.loginScreenFieldHint,
                      ),
                      filled: true,
                      fillColor: isSaving
                          ? const Color(0xFFF5F7FB)
                          : Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: _fieldError != null || isOverLimit
                              ? AppColors.errorTextColor
                              : AppColors.fieldBorderColor,
                          width: 1.4,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: _fieldError != null || isOverLimit
                              ? AppColors.errorTextColor
                              : AppColors.loginScreenIconBg,
                          width: 1.6,
                        ),
                      ),
                      disabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColors.fieldBorderColor,
                        ),
                      ),
                    ),
                  ),
                  if (_fieldError != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      _fieldError!,
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.errorTextColor,
                      ),
                    ),
                  ],
                  if (_generalError != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.errorBgColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _generalError!,
                        style: GoogleFonts.dmSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.errorTextColor,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isSaving ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.loginScreenIconBg,
                        disabledBackgroundColor: AppColors.loginScreenIconBg
                            .withValues(alpha: 0.65),
                        foregroundColor: Colors.white,
                        disabledForegroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (isSaving) ...[
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Saving…',
                              style: GoogleFonts.dmSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ] else ...[
                            Icon(
                              _isEditing
                                  ? Icons.check_rounded
                                  : Icons.favorite_border_rounded,
                              size: 19,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _isEditing
                                  ? 'Save changes'
                                  : 'Save to favorites',
                              style: GoogleFonts.dmSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedCityCard(bool isSaving) {
    final city = _selectedCity!;
    final iconCode = city.weather?.condition?.icon ?? 'cloud-sun';
    final weatherEnum = _appModel.getWeatherEnum(iconCode);
    final subtitleParts = <String>[
      if (city.country != null && city.country!.isNotEmpty) city.country!,
      if (city.region != null && city.region!.isNotEmpty) city.region!,
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.homeScreenBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _appModel.getWeatherIconBg(weatherEnum),
              borderRadius: BorderRadius.circular(12),
            ),
            child: SvgPicture.asset(
              _appModel.getWeatherIcon(weatherEnum),
              width: 22,
              height: 22,
              colorFilter: ColorFilter.mode(
                _appModel.getWeatherIconColor(weatherEnum),
                BlendMode.srcIn,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  city.name ?? '',
                  style: GoogleFonts.sora(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.loginScreenPrimaryText,
                  ),
                ),
                if (subtitleParts.isNotEmpty)
                  Text(
                    subtitleParts.join(' · '),
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      color: AppColors.loginScreenSecondaryText,
                    ),
                  ),
              ],
            ),
          ),
          if (!_isEditing && widget.initialCity == null)
            TextButton(
              onPressed: isSaving
                  ? null
                  : () {
                      setState(() {
                        _selectedCity = null;
                        _generalError = null;
                      });
                      if (_pickerCities.isEmpty) {
                        _loadPickerCities();
                      }
                    },
              child: Text(
                'Change',
                style: GoogleFonts.dmSans(
                  fontWeight: FontWeight.w600,
                  color: AppColors.loginScreenIconBg,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCityPickerSection(bool isSaving) {
    final savedIds = _favoritesController.favorites
        .map((e) => e.city.id)
        .whereType<String>()
        .toSet();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select a city',
          style: GoogleFonts.dmSans(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.loginScreenSecondaryText,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _citySearchController,
          enabled: !isSaving,
          onChanged: (val) => _loadPickerCities(val),
          decoration: InputDecoration(
            prefixIcon: const Icon(
              Icons.search,
              size: 20,
              color: AppColors.loginScreenSecondaryText,
            ),
            hintText: 'Search cities…',
            hintStyle: GoogleFonts.dmSans(
              fontSize: 14,
              color: AppColors.loginScreenFieldHint,
            ),
            filled: true,
            fillColor: AppColors.homeScreenBg,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          constraints: const BoxConstraints(maxHeight: 190),
          decoration: BoxDecoration(
            color: AppColors.homeScreenBg,
            borderRadius: BorderRadius.circular(16),
          ),
          child: _isPickerLoading
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.2),
                    ),
                  ),
                )
              : _pickerCities.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(18),
                  child: Center(
                    child: Text(
                      'No matching cities found.',
                      style: GoogleFonts.dmSans(
                        fontSize: 13,
                        color: AppColors.loginScreenSecondaryText,
                      ),
                    ),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  itemCount: _pickerCities.length,
                  separatorBuilder: (_, _) => const Divider(
                    height: 1,
                    color: AppColors.fieldBorderColor,
                  ),
                  itemBuilder: (context, index) {
                    final city = _pickerCities[index];
                    final alreadySaved = savedIds.contains(city.id);
                    return ListTile(
                      dense: true,
                      onTap: isSaving
                          ? null
                          : () {
                              setState(() {
                                _selectedCity = city;
                                _generalError = null;
                              });
                            },
                      title: Text(
                        city.name ?? '',
                        style: GoogleFonts.sora(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.loginScreenPrimaryText,
                        ),
                      ),
                      subtitle: Text(
                        '${city.country ?? ''} · ${city.region ?? ''}',
                        style: GoogleFonts.dmSans(
                          fontSize: 12,
                          color: AppColors.loginScreenSecondaryText,
                        ),
                      ),
                      trailing: alreadySaved
                          ? Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.weatherIconBlueColor,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                'Saved',
                                style: GoogleFonts.dmSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.loginScreenIconBg,
                                ),
                              ),
                            )
                          : const Icon(
                              Icons.add_circle_outline_rounded,
                              color: AppColors.loginScreenIconBg,
                              size: 20,
                            ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _DeleteFavoriteDialog extends StatefulWidget {
  const _DeleteFavoriteDialog({required this.favorite});

  final FavoriteItem favorite;

  @override
  State<_DeleteFavoriteDialog> createState() => _DeleteFavoriteDialogState();
}

class _DeleteFavoriteDialogState extends State<_DeleteFavoriteDialog> {
  final FavoritesController _favoritesController =
      Get.isRegistered<FavoritesController>()
      ? Get.find<FavoritesController>()
      : Get.put(FavoritesController());

  String? _errorMsg;

  Future<void> _confirmDelete() async {
    if (_favoritesController.isDeleting.value) return;
    setState(() => _errorMsg = null);

    final result = await _favoritesController.deleteFavorite(widget.favorite.id);
    if (!mounted) return;

    if (result.$1) {
      Navigator.of(context).pop(true);
    } else if (result.$2 != null) {
      setState(() => _errorMsg = result.$2);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cityName = widget.favorite.city.name ?? 'this city';
    final note = widget.favorite.note?.trim() ?? '';
    final description = note.isNotEmpty
        ? 'This deletes "$note" from your favorites.'
        : 'This removes $cityName from your favorites.';

    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Obx(() {
            final isDeleting = _favoritesController.isDeleting.value;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: AppColors.errorBgColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.deleteButtonColor,
                    size: 26,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Remove $cityName?',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.sora(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppColors.loginScreenPrimaryText,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.dmSans(
                    fontSize: 14,
                    height: 1.45,
                    color: AppColors.loginScreenSecondaryText,
                  ),
                ),
                if (_errorMsg != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _errorMsg!,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      color: AppColors.errorTextColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isDeleting ? null : _confirmDelete,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deleteButtonColor,
                      disabledBackgroundColor: AppColors.deleteButtonColor
                          .withValues(alpha: 0.6),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: isDeleting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Delete',
                            style: GoogleFonts.dmSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: isDeleting
                        ? null
                        : () => Navigator.of(context).pop(false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.loginScreenPrimaryText,
                      side: const BorderSide(color: AppColors.fieldBorderColor),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: GoogleFonts.dmSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
