class ApiConfig {
  ApiConfig._();

  static const String baseUrl = 'http://10.56.132.93:8000';

  static const String apiPrefix = '';

  static String get apiBaseUrl => '$baseUrl$apiPrefix';
}