class SignupResponse {
  final String message;

  SignupResponse({
    required this.message
});

  factory SignupResponse.fromJson(Map<String, dynamic> json) {
    return SignupResponse(
        message: json['message'] as String  // this shows user created successfully from the backend.
    );
  }
}