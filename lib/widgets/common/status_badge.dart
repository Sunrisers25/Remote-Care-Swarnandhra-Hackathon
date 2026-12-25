import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/engine/monitoring_engine.dart';

class StatusBadge extends StatelessWidget {
  final MonitoringStatus status;
  final bool isCompact;

  const StatusBadge({
    super.key,
    required this.status,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color textColor;
    Color dotColor;
    String label;

    switch (status) {
      case MonitoringStatus.normal:
        bg = AppColors.statusNormalBg;
        textColor = AppColors.statusNormalText;
        dotColor = AppColors.statusNormal;
        label = isCompact ? 'Normal' : 'NORMAL';
        break;
      case MonitoringStatus.attention:
        bg = AppColors.statusAttentionBg;
        textColor = AppColors.statusAttentionText;
        dotColor = AppColors.statusAttention;
        label = isCompact ? 'Attention' : 'ATTENTION';
        break;
      case MonitoringStatus.requiresReview:
        bg = AppColors.statusConcerningBg;
        textColor = AppColors.statusConcerningText;
        dotColor = AppColors.statusConcerning;
        label = isCompact ? 'Review' : 'REQUIRES REVIEW';
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 8 : 10,
        vertical: isCompact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: textColor,
                fontSize: isCompact ? 10 : 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.1,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
