class AppConfig {
  AppConfig._();

  /// Development mode.
  ///
  /// Keep this TRUE while the ML service
  /// is not available.
  static const bool useMockInterviewData = false;

  /// Maximum number of attempts when
  /// retrying an ML/backend request.
  static const int maxRetryAttempts = 2;

  /// Delay before retrying a failed request.
  static const Duration retryDelay =
  Duration(seconds: 2);
}