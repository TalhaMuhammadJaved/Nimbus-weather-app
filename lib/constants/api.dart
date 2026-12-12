class ApiEndpoints {
  static const _baseUrl = "https://nimbus-api-vtoz.onrender.com/api/v1";
  static const login = "$_baseUrl/auth/login";
  static const me = "$_baseUrl/auth/me";
  static const signUp = "$_baseUrl/auth/register";
  static const String regionApi = '$_baseUrl/cities/regions';
  static const String favoritesApi = '$_baseUrl/favorites';

  static String citiesApi({
    int page = 1,
    int limit = 8,
    String? search,
    String? region,
  }) {
    final query = <String, String>{
      'page': '$page',
      'limit': '$limit',
    };
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    if (region != null && region.trim().isNotEmpty && region != 'All') {
      query['region'] = region.trim();
    }
    return Uri.parse('$_baseUrl/cities').replace(queryParameters: query).toString();
  }

  static String cityDetailApi(String cityId) => '$_baseUrl/cities/$cityId';
  static String cityWeatherApi(String cityId) => '$_baseUrl/cities/$cityId/weather';
  static String cityForecastApi(String cityId, {int days = 5}) =>
      '$_baseUrl/cities/$cityId/forecast?days=$days';
  static String cityPlacesApi(String cityId) => '$_baseUrl/cities/$cityId/places';
  static String favoriteByIdApi(int id) => '$_baseUrl/favorites/$id';
}
