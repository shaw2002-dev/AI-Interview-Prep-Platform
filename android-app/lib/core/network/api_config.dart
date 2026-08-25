class ApiConfig {
  ApiConfig._();

  static const String baseUrl = 'http://10.192.75.30:8000';

  static const String apiPrefix = '';

  static String get apiBaseUrl => '$baseUrl$apiPrefix';
}