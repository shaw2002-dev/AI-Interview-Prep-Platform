class ApiConfig {
  ApiConfig._();

  static const String baseUrl = 'http://10.0.2.2:8000';

  static const String apiPrefix = '';

  static String get apiBaseUrl => '$baseUrl$apiPrefix';
}