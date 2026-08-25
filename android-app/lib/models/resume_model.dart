class ResumeUploadResponse {
  final String fileName;
  final DateTime uploadedAt;
  final String message;

  ResumeUploadResponse({
    required this.fileName,
    required this.uploadedAt,
    required this.message,
  });

  factory ResumeUploadResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    return ResumeUploadResponse(
      fileName: json['file_name'] ?? '',
      uploadedAt: DateTime.parse(
        json['uploaded_at'],
      ),
      message: json['message'] ?? '',
    );
  }
}

class ResumeData {
  final String name;
  final List<String> skills;
  final List<String> projects;
  final List<String> experience;
  final List<String> education;

  ResumeData({
    required this.name,
    required this.skills,
    required this.projects,
    required this.experience,
    required this.education,
  });

  factory ResumeData.fromJson(
      Map<String, dynamic> json,
      ) {
    return ResumeData(
      name: json['name'] ?? '',
      skills: List<String>.from(
        json['skills'] ?? [],
      ),
      projects: List<String>.from(
        json['projects'] ?? [],
      ),
      experience: List<String>.from(
        json['experience'] ?? [],
      ),
      education: List<String>.from(
        json['education'] ?? [],
      ),
    );
  }
}

class ResumeParseResponse {
  final String message;
  final ResumeData resume;

  ResumeParseResponse({
    required this.message,
    required this.resume,
  });

  factory ResumeParseResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    return ResumeParseResponse(
      message: json['message'] ?? '',
      resume: ResumeData.fromJson(
        json['resume'] ?? {},
      ),
    );
  }
}