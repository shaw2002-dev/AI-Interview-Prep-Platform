class ApiConfig {
  ApiConfig._();

  static const String baseUrl = 'http://172.23.137.30:8000';

  static const String apiPrefix = '';

  static String get apiBaseUrl => '$baseUrl$apiPrefix';
}