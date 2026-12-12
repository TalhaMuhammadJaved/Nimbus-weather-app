import 'dart:convert';

import 'package:get/get.dart';
import 'package:untitled/constants/api.dart';
import 'package:untitled/controllers/api_controller.dart';
import 'package:untitled/models/city_model.dart';
import 'package:untitled/models/forecast_model.dart';
import 'package:untitled/models/place_model.dart';
import 'package:untitled/models/weather_model.dart';

class CityDetailController extends GetxController {
  final String cityId;
  final City? initialCity;

  CityDetailController({required this.cityId, this.initialCity});

  final ApiController _apiController = ApiController();

  RxBool isLoading = true.obs;
  RxnString errorMessage = RxnString();

  City? city;
  Weather? weather;
  List<ForecastDay> forecast = [];
  List<Place> places = [];

  @override
  void onInit() {
    super.onInit();
    city = initialCity;
    loadDetails();
  }

  Future<void> loadDetails() async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final responses = await Future.wait([
        _apiController.get(url: ApiEndpoints.cityDetailApi(cityId)),
        _apiController.get(url: ApiEndpoints.cityWeatherApi(cityId)),
        _apiController.get(url: ApiEndpoints.cityForecastApi(cityId, days: 5)),
        _apiController.get(url: ApiEndpoints.cityPlacesApi(cityId)),
      ]);

      final cityRes = responses[0];
      final weatherRes = responses[1];
      final forecastRes = responses[2];
      final placesRes = responses[3];

      final allOk =
          (cityRes.$1 == 200 || cityRes.$1 == 201) &&
          (weatherRes.$1 == 200 || weatherRes.$1 == 201) &&
          (forecastRes.$1 == 200 || forecastRes.$1 == 201) &&
          (placesRes.$1 == 200 || placesRes.$1 == 201);

      if (!allOk) {
        final failed = responses.firstWhere(
          (r) => r.$1 != 200 && r.$1 != 201,
          orElse: () => cityRes,
        );
        String msg = 'Could not load weather details. Please try again.';
        if (failed.$1 == 707) {
          msg = 'No internet connection. Check your network and try again.';
        } else {
          try {
            final decoded = jsonDecode(failed.$2);
            if (decoded['error']?['message'] != null) {
              msg = decoded['error']['message'].toString();
            }
          } catch (_) {}
        }
        errorMessage.value = msg;
        return;
      }

      final cityJson = jsonDecode(cityRes.$2);
      if (cityJson['data'] != null) {
        city = City.fromJson(cityJson['data']);
      }

      final weatherJson = jsonDecode(weatherRes.$2);
      if (weatherJson['data'] != null) {
        weather = Weather.fromJson(weatherJson['data']);
      }

      forecast = forecastListFromJson(forecastRes.$2);
      places = placesListFromJson(placesRes.$2);
    } catch (_) {
      errorMessage.value = 'Could not load weather details. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }
}
