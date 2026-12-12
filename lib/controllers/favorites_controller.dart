import 'dart:convert';

import 'package:get/get.dart';
import 'package:untitled/constants/api.dart';
import 'package:untitled/controllers/api_controller.dart';
import 'package:untitled/models/cities_model.dart';
import 'package:untitled/models/city_model.dart';
import 'package:untitled/models/favorite_model.dart';

class FavoritesController extends GetxController {
  final ApiController _apiController = ApiController();

  RxList<FavoriteItem> favorites = <FavoriteItem>[].obs;
  RxBool isLoading = false.obs;
  RxnString errorMessage = RxnString();
  RxBool isSaving = false.obs;
  RxBool isDeleting = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchFavorites();
  }

  FavoriteItem? findByCityId(String? cityId) {
    if (cityId == null) return null;
    for (final item in favorites) {
      if (item.city.id == cityId) return item;
    }
    return null;
  }

  Future<void> fetchFavorites() async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final response = await _apiController.get(
        url: ApiEndpoints.favoritesApi,
        isSecured: true,
      );

      if (response.$1 == 200 || response.$1 == 201) {
        final parsed = favoritesResponseFromJson(response.$2);
        favorites.assignAll(parsed.data);
      } else if (response.$1 != 401) {
        errorMessage.value = _extractErrorMessage(
          response.$2,
          fallback: response.$1 == 707
              ? 'No internet connection. Check your network and try again.'
              : 'Could not load your saved cities. Please try again.',
        );
      }
    } catch (_) {
      errorMessage.value = 'Could not load your saved cities. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<(bool, String?, String?)> addFavorite({
    required String cityId,
    String? note,
  }) async {
    if (isSaving.value) return (false, null, null);
    isSaving.value = true;

    try {
      final trimmedNote = note?.trim() ?? '';
      final body = <String, dynamic>{
        'cityId': cityId,
        if (trimmedNote.isNotEmpty) 'note': trimmedNote,
      };

      final response = await _apiController.post(
        url: ApiEndpoints.favoritesApi,
        body: body,
        isSecured: true,
      );

      if (response.$1 == 201 || response.$1 == 200) {
        await fetchFavorites();
        return (true, null, null);
      }

      if (response.$1 == 401) {
        return (false, null, null);
      }

      final parsed = _parseValidationOrConflict(response.$1, response.$2);
      return (false, parsed.$1, parsed.$2);
    } catch (_) {
      return (false, 'Something went wrong while saving.', null);
    } finally {
      isSaving.value = false;
    }
  }

  Future<(bool, String?, String?)> updateFavoriteNote({
    required int favoriteId,
    required String note,
  }) async {
    if (isSaving.value) return (false, null, null);
    isSaving.value = true;

    try {
      final trimmedNote = note.trim();
      final response = await _apiController.patch(
        url: ApiEndpoints.favoriteByIdApi(favoriteId),
        body: {'note': trimmedNote},
        isSecured: true,
      );

      if (response.$1 == 200 || response.$1 == 201) {
        try {
          final decoded = jsonDecode(response.$2);
          final data = decoded['data'];
          if (data is Map<String, dynamic>) {
            final updated = FavoriteItem.fromJson(data);
            final index = favorites.indexWhere((e) => e.id == favoriteId);
            if (index != -1) {
              favorites[index] = updated;
            } else {
              await fetchFavorites();
            }
          } else {
            await fetchFavorites();
          }
        } catch (_) {
          await fetchFavorites();
        }
        return (true, null, null);
      }

      if (response.$1 == 401) {
        return (false, null, null);
      }

      final parsed = _parseValidationOrConflict(response.$1, response.$2);
      return (false, parsed.$1, parsed.$2);
    } catch (_) {
      return (false, 'Something went wrong while updating.', null);
    } finally {
      isSaving.value = false;
    }
  }

  Future<(bool, String?)> deleteFavorite(int favoriteId) async {
    if (isDeleting.value) return (false, null);
    isDeleting.value = true;

    try {
      final response = await _apiController.delete(
        url: ApiEndpoints.favoriteByIdApi(favoriteId),
        isSecured: true,
      );

      if (response.$1 == 204 || response.$1 == 200) {
        favorites.removeWhere((item) => item.id == favoriteId);
        return (true, null);
      }

      if (response.$1 == 404) {
        await fetchFavorites();
        return (true, null);
      }

      if (response.$1 == 401) {
        return (false, null);
      }

      return (
        false,
        _extractErrorMessage(
          response.$2,
          fallback: 'Failed to remove favorite. Please try again.',
        ),
      );
    } catch (_) {
      return (false, 'Failed to remove favorite. Please try again.');
    } finally {
      isDeleting.value = false;
    }
  }

  Future<List<City>> fetchCitiesForPicker({String? search}) async {
    try {
      final response = await _apiController.get(
        url: ApiEndpoints.citiesApi(page: 1, limit: 30, search: search),
      );
      if (response.$1 == 200 || response.$1 == 201) {
        final parsed = citiesFromJson(response.$2);
        return parsed.data ?? [];
      }
    } catch (_) {}
    return [];
  }

  (String?, String?) _parseValidationOrConflict(int statusCode, String body) {
    try {
      final decoded = jsonDecode(body);
      final error = decoded['error'];
      if (error is Map<String, dynamic>) {
        final code = error['code']?.toString();
        final message = error['message']?.toString();
        final fields = error['fields'];
        if (statusCode == 400 && fields is Map && fields['note'] != null) {
          return (null, fields['note'].toString());
        }
        if (statusCode == 409 || code == 'ALREADY_SAVED') {
          return (message ?? 'This city is already in your favorites.', null);
        }
        if (message != null && message.isNotEmpty) {
          return (message, null);
        }
      }
    } catch (_) {}
    if (statusCode == 409) {
      return ('This city is already in your favorites.', null);
    }
    return ('Unable to save favorite. Please try again.', null);
  }

  String _extractErrorMessage(String body, {required String fallback}) {
    try {
      final decoded = jsonDecode(body);
      final error = decoded['error'];
      if (error is Map && error['message'] != null) {
        return error['message'].toString();
      }
    } catch (_) {}
    return fallback;
  }
}
