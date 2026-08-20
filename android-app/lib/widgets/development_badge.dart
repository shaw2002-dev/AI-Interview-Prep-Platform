import 'package:flutter/material.dart';

import '../core/constants/app_config.dart';
import '../core/theme/app_colors.dart';

class DevelopmentBadge
    extends StatelessWidget {
  const DevelopmentBadge({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (!AppConfig.useMockInterviewData) {
      return const SizedBox.shrink();
    }

    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: const Color(
          0xFFFFF4D6,
        ),
        borderRadius:
        BorderRadius.circular(30),
        border: Border.all(
          color: const Color(
            0xFFE5B93F,
          ),
        ),
      ),
      child: const Row(
        mainAxisSize:
        MainAxisSize.min,
        children: [
          Icon(
            Icons.code_rounded,
            size: 13,
            color: Color(
              0xFF9A7100,
            ),
          ),
          SizedBox(width: 5),
          Text(
            'DEV MODE',
            style: TextStyle(
              fontSize: 9,
              fontWeight:
              FontWeight.w800,
              letterSpacing: 0.6,
              color: Color(
                0xFF9A7100,
              ),
            ),
          ),
        ],
      ),
    );
  }
}