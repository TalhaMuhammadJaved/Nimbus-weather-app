import 'dart:ui';

import 'package:get/get.dart';
import 'package:untitled/constants/app_assets.dart';
import 'package:untitled/constants/app_colors.dart';
import 'package:untitled/models/app_enums.dart';

class AppModel extends GetxController {
  WeatherEnum getWeatherEnum(String appIcons) {
    switch (appIcons.toLowerCase()) {
      case 'sun':
      case 'clear':
        return WeatherEnum.sun;
      case 'cloud':
      case 'cloudy':
      case 'overcast':
        return WeatherEnum.cloud;
      case 'cloud-rain':
      case 'rain':
        return WeatherEnum.cloudRain;
      case 'cloud-sun':
      case 'partly-cloudy':
        return WeatherEnum.cloudSun;
      default:
        return WeatherEnum.cloudSun;
    }
  }

  String getWeatherIcon(WeatherEnum weatherData) {
    switch (weatherData) {
      case WeatherEnum.sun:
        return AppAssets.svgSunIcon;
      case WeatherEnum.cloud:
        return AppAssets.svgCloudIcon;
      case WeatherEnum.cloudSun:
        return AppAssets.svgCloudSunIcon;
      case WeatherEnum.cloudRain:
        return AppAssets.svgRainIcon;
    }
  }

  Color getWeatherIconColor(WeatherEnum weatherData) {
    switch (weatherData) {
      case WeatherEnum.sun:
        return AppColors.weatherIconDarkYellowColor;
      case WeatherEnum.cloud:
        return AppColors.weatherIconDarkBlueColor;
      case WeatherEnum.cloudRain:
        return AppColors.weatherIconDarkBlueColor;
      case WeatherEnum.cloudSun:
        return AppColors.weatherIconDarkYellowColor;
    }
  }

  Color getWeatherIconBg(WeatherEnum weatherData) {
    switch (weatherData) {
      case WeatherEnum.sun:
        return AppColors.weatherIconYellowColor;
      case WeatherEnum.cloud:
        return AppColors.weatherIconBlueColor;
      case WeatherEnum.cloudRain:
        return AppColors.weatherIconBlueColor;
      case WeatherEnum.cloudSun:
        return AppColors.weatherIconYellowColor;
    }
  }
}
