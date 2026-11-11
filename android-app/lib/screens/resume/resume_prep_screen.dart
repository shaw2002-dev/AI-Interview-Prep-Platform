import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/resume_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/resume_model.dart';
import '../../widgets/ai_background.dart';

class ResumePrepScreen extends StatelessWidget {
  ResumePrepScreen({super.key});

  final ResumeController controller =
  Get.put(ResumeController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AiBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isMobile =
                  constraints.maxWidth < 600;

              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 18 : 40,
                  vertical: 24,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 900,
                    ),
                    child: Obx(
                          () => _buildContent(isMobile),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContent(bool isMobile) {
    final resume = controller.resumeData.value;

    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        _buildHeader(isMobile),

        const SizedBox(height: 28),

        _buildUploadCard(isMobile),

        const SizedBox(height: 20),

        if (controller.errorMessage.value.isNotEmpty)
          _buildMessageCard(
            controller.errorMessage.value,
            false,
          ),

        if (controller.successMessage.value.isNotEmpty)
          _buildMessageCard(
            controller.successMessage.value,
            true,
          ),

        if (resume != null) ...[
          const SizedBox(height: 20),
          _buildResumeAction(resume),
        ],
      ],
    );
  }

  Widget _buildHeader(bool isMobile) {
    return Row(
      children: [
        IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(
            Icons.arrow_back_rounded,
          ),
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor:
            AppColors.textPrimary,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                'Resume Preparation',
                style: TextStyle(
                  fontSize: isMobile ? 27 : 34,
                  fontWeight: FontWeight.w800,
                  color:
                  AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Get interview preparation tailored to your resume.',
                style: AppTextStyles.body,
              ),
            ],
          ),
        ),

        const Icon(
          Icons.description_rounded,
          color: AppColors.primary,
        ),
      ],
    );
  }


  Widget _buildResumeAction(ResumeData resume) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(
          AppDimensions.radiusLarge,
        ),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF16A36A),
                size: 24,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Resume Ready',
                  style: AppTextStyles.heading3,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          const Text(
            'Your resume has been successfully processed. '
                'You can now start a personalized interview.',
            style: AppTextStyles.body,
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Get.toNamed(
                  '/interview-setup',
                  arguments: {
                    'isResumeBased': true,
                    'resumeData': resume,
                  },
                );
              },
              icon: const Icon(
                Icons.play_arrow_rounded,
              ),
              label: const Text(
                'Start Resume-Based Interview',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadCard(bool isMobile) {
    final file =
        controller.selectedResume.value;

    final isUploading =
        controller.isUploading.value;

    final isParsing =
        controller.isParsing.value;

    final isBusy =
        isUploading || isParsing;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(
        isMobile ? 22 : 30,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(
          AppDimensions.radiusLarge,
        ),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        children: [
          Container(
            height: 70,
            width: 70,
            decoration: BoxDecoration(
              color: AppColors.primary
                  .withValues(alpha: 0.08),
              borderRadius:
              BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.picture_as_pdf_rounded,
              size: 34,
              color: AppColors.primary,
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'Upload your resume',
            style: AppTextStyles.heading3,
          ),

          const SizedBox(height: 7),

          const Text(
            'Upload your PDF resume and let AI analyze your skills, projects, experience and education.',
            textAlign: TextAlign.center,
            style: AppTextStyles.body,
          ),

          const SizedBox(height: 22),

          if (file != null)
            _buildSelectedFile(file),

          const SizedBox(height: 18),

          OutlinedButton.icon(
            onPressed:
            isBusy ? null : _pickResume,
            icon: const Icon(
              Icons.upload_file_rounded,
            ),
            label: Text(
              file == null
                  ? 'Choose Resume'
                  : 'Change Resume',
            ),
          ),

          if (file != null) ...[
            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed:
                isBusy
                    ? null
                    : controller
                    .uploadAndParse,
                icon: isBusy
                    ? const SizedBox(
                  height: 18,
                  width: 18,
                  child:
                  CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Icon(
                  Icons.auto_awesome_rounded,
                ),
                label: Text(
                  isUploading
                      ? 'Uploading...'
                      : isParsing
                      ? 'Analyzing Resume...'
                      : 'Analyze Resume',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSelectedFile(File file) {
    final fileName =
        file.path.split(Platform.pathSeparator).last;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius:
        BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.picture_as_pdf_rounded,
            color: AppColors.primary,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              fileName,
              maxLines: 1,
              overflow:
              TextOverflow.ellipsis,
              style:
              AppTextStyles.bodyMedium,
            ),
          ),

          IconButton(
            onPressed:
            controller.clearResume,
            icon: const Icon(
              Icons.close_rounded,
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildMessageCard(
      String message,
      bool success,
      ) {
    final backgroundColor = success
        ? const Color(0xFF1F3B32)
        : const Color(0xFF402529);

    final accentColor = success
        ? const Color(0xFF65D6A0)
        : const Color(0xFFFF7373);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            success
                ? Icons.check_circle_rounded
                : Icons.error_rounded,
            color: accentColor,
            size: 24,
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Color(0xFFF1F5F9),
                fontSize: 14,
                height: 1.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickResume() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (files.isEmpty) {
      return;
    }

    final path = files.first.path;

    if (path == null || path.isEmpty) {
      return;
    }

    final file = File(path);

    controller.selectResume(file);
  }
}