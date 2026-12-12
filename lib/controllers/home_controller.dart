import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:untitled/constants/api.dart';
import 'package:untitled/controllers/api_controller.dart';
import 'package:untitled/models/cities_model.dart';
import 'package:untitled/models/city_model.dart';

class HomeController extends GetxController {
  RxList<String> regions = <String>[].obs;
  List<City> citiesWeather = [];

  RxInt selectedRegionIndex = 0.obs;
  RxInt citiesCount = 0.obs;

  RxBool isRegionLoading = false.obs;
  RxBool isCitiesCountLoading = false.obs;
  int cityPage = 1;

  bool hasNext = true;
  bool isCitiesLoading = false;
  bool isInitialLoading = true;
  String? errorMessage;
  String searchQuery = '';

  Timer? _debounce;
  int _requestToken = 0;

  @override
  void onReady() {
    getRegion();
    getcities(reset: true);
    super.onReady();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }

  String? get _activeRegion {
    if (selectedRegionIndex.value <= 0 ||
        selectedRegionIndex.value >= regions.length) {
      return null;
    }
    return regions[selectedRegionIndex.value];
  }

  void onSearchChanged(String value) {
    searchQuery = value;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      getcities(reset: true);
    });
  }

  void clearSearch() {
    _debounce?.cancel();
    searchQuery = '';
    getcities(reset: true);
  }

  void changeRegion(int index) {
    if (selectedRegionIndex.value == index) return;
    selectedRegionIndex.value = index;
    getcities(reset: true);
  }

  Future<void> retry() async {
    if (regions.isEmpty) {
      getRegion();
    }
    await getcities(reset: true);
  }

  Future<void> getRegion() async {
    isRegionLoading.value = true;
    isCitiesCountLoading.value = true;

    try {
      var response = await ApiController().get(url: ApiEndpoints.regionApi);
      if (response.$1 == 200 || response.$1 == 201) {
        final regionResponse = jsonDecode(response.$2);
        final listOfRegion = regionResponse['data'] as List<dynamic>? ?? [];
        final loadedRegions = <String>['All'];
        int total = 0;
        for (var region in listOfRegion) {
          total += (region['count'] as num?)?.toInt() ?? 0;
          if (region['name'] != null) {
            loadedRegions.add(region['name'].toString());
          }
        }
        regions.assignAll(loadedRegions);
        if (searchQuery.trim().isEmpty && selectedRegionIndex.value == 0) {
          citiesCount.value = total;
        }
      }
    } catch (_) {
      // Keep UI recoverable via retry on cities list
    } finally {
      isRegionLoading.value = false;
      isCitiesCountLoading.value = false;
    }
  }

  Future<void> getcities({bool reset = false}) async {
    if (reset) {
      _requestToken++;
      cityPage = 1;
      hasNext = true;
      citiesWeather.clear();
      errorMessage = null;
      isInitialLoading = true;
      isCitiesLoading = false;
      isCitiesCountLoading.value = true;
      update();
    } else {
      if (!hasNext || isCitiesLoading || isInitialLoading) return;
    }

    final currentToken = _requestToken;
    isCitiesLoading = true;
    errorMessage = null;
    update();

    try {
      final response = await ApiController().get(
        url: ApiEndpoints.citiesApi(
          page: cityPage,
          search: searchQuery,
          region: _activeRegion,
        ),
      );

      if (currentToken != _requestToken) return;

      if (response.$1 == 200 || response.$1 == 201) {
        final cities = citiesFromJson(response.$2);
        if (cities.data != null) {
          citiesWeather.addAll(cities.data!);
        }
        hasNext = cities.meta?.hasNext ?? false;
        citiesCount.value = cities.meta?.total ?? citiesWeather.length;
        cityPage++;
      } else {
        String message = "Check your connection or the server, then try again.";
        try {
          final decoded = jsonDecode(response.$2);
          final err = decoded['error'];
          if (err is Map && err['message'] != null) {
            message = err['message'].toString();
          }
        } catch (_) {
          if (response.$1 == 707) {
            message = "No internet connection. Check your network and try again.";
          }
        }
        errorMessage = message;
      }
    } catch (_) {
      if (currentToken != _requestToken) return;
      errorMessage = "Check your connection or the server, then try again.";
    } finally {
      if (currentToken == _requestToken) {
        isCitiesLoading = false;
        isInitialLoading = false;
        isCitiesCountLoading.value = false;
        update();
      }
    }
  }

  Future<void> getAllCities() async {
    await getcities(reset: true);
  }
}
