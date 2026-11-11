import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class InterviewErrorState
    extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  final VoidCallback onExit;

  const InterviewErrorState({
    super.key,
    required this.message,
    this.onRetry,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding:
        const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints:
          const BoxConstraints(
            maxWidth: 500,
          ),
          child: Container(
            padding:
            const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
              BorderRadius.circular(24),
              border: Border.all(
                color: AppColors.border,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black
                      .withValues(
                    alpha: 0.04,
                  ),
                  blurRadius: 30,
                  offset:
                  const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize:
              MainAxisSize.min,
              children: [
                Container(
                  height: 60,
                  width: 60,
                  decoration: BoxDecoration(
                    color:
                    const Color(
                      0xFFFFF2F2,
                    ),
                    borderRadius:
                    BorderRadius.circular(
                      18,
                    ),
                  ),
                  child: const Icon(
                    Icons.cloud_off_rounded,
                    color:
                    Color(0xFFD14343),
                    size: 30,
                  ),
                ),

                const SizedBox(height: 18),

                const Text(
                  'Interview service unavailable',
                  textAlign:
                  TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight:
                    FontWeight.w800,
                    color:
                    AppColors.textPrimary,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  message,
                  textAlign:
                  TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color:
                    AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: 24),

                if (onRetry != null) ...[
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(
                        Icons.refresh_rounded,
                      ),
                      label: const Text(
                        'Try Again',
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),
                ],

                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    onPressed: onExit,
                    child: const Text(
                      'Exit Interview',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}