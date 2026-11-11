import 'dart:io';
import 'dart:convert';

import 'package:get/get.dart';

import '../models/resume_model.dart';
import '../services/resume_service.dart';

class ResumeController extends GetxController {
  final ResumeService _resumeService =
  ResumeService();

  // Selected PDF
  final Rxn<File> selectedResume = Rxn<File>();

  // Upload state
  final isUploading = false.obs;

  // Parsing state
  final isParsing = false.obs;

  // Uploaded resume information
  final Rxn<ResumeUploadResponse> uploadResponse =
  Rxn<ResumeUploadResponse>();

  // Parsed resume information
  final Rxn<ResumeData> resumeData =
  Rxn<ResumeData>();

  // Error message
  final errorMessage = ''.obs;

  // Success message
  final successMessage = ''.obs;

  bool get hasResume =>
      selectedResume.value != null ||
          uploadResponse.value != null;

  bool get hasResumeData =>
      resumeData.value != null;

  void selectResume(File file) {
    selectedResume.value = file;

    errorMessage.value = '';
    successMessage.value = '';

    // New file means old parsed data should not be displayed.
    resumeData.value = null;
  }

  Future<bool> uploadResume() async {
    final file = selectedResume.value;

    if (file == null) {
      errorMessage.value =
      'Please select a resume first.';
      return false;
    }

    if (!file.path.toLowerCase().endsWith('.pdf')) {
      errorMessage.value =
      'Only PDF resumes are supported.';
      return false;
    }

    try {
      isUploading.value = true;

      errorMessage.value = '';
      successMessage.value = '';

      final result =
      await _resumeService.uploadResume(
        file.path,
      );

      uploadResponse.value = result;

      successMessage.value =
      'Resume uploaded successfully.';

      return true;
    } catch (e) {
      errorMessage.value =
          _cleanError(e);
      return false;
    } finally {
      isUploading.value = false;
    }
  }

  Future<bool> parseResume() async {
    try {
      isParsing.value = true;
      errorMessage.value = '';
      successMessage.value = '';

      final result = await _resumeService.parseResume();

      resumeData.value = result.resume;
      successMessage.value = 'Resume analyzed successfully.';

      return true;
    } catch (e) {
      errorMessage.value = _cleanError(e);
      successMessage.value = '';
      return false;
    } finally {
      isParsing.value = false;
    }
  }

  Future<bool> uploadAndParse() async {
    final uploaded = await uploadResume();

    if (!uploaded) {
      return false;
    }

    return await parseResume();
  }

  void clearResume() {
    selectedResume.value = null;
    uploadResponse.value = null;
    resumeData.value = null;

    errorMessage.value = '';
    successMessage.value = '';
  }

  String _cleanError(dynamic error) {
    String message = error.toString();

    // Remove Exception prefix
    if (message.startsWith('Exception: ')) {
      message = message.substring(11);
    }

    // Extract the detail message from JSON
    try {
      final decoded = jsonDecode(message);

      if (decoded is Map<String, dynamic> &&
          decoded['detail'] is String) {
        return decoded['detail'];
      }
    } catch (_) {
      // If the error is not JSON, use the original message.
    }

    return message;
  }
}