import 'package:material_ui/material_ui.dart';

import '../models/enums.dart';
import '../theme/app_colors.dart';

/// Color-coded status pill badge for service requests.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  final RequestStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color bg;
    Color fg;
    IconData icon;

    switch (status) {
      case RequestStatus.open:
        bg = isDark ? AppColors.infoContainerDark : AppColors.infoContainerLight;
        fg = isDark ? const Color(0xFF7DD3FC) : const Color(0xFF0369A1);
        icon = Icons.radio_button_unchecked;
      case RequestStatus.inProgress:
        bg = isDark
            ? AppColors.warningContainerDark
            : AppColors.warningContainerLight;
        fg = isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309);
        icon = Icons.timelapse;
      case RequestStatus.resolved:
        bg = isDark
            ? AppColors.successContainerDark
            : AppColors.successContainerLight;
        fg = isDark ? const Color(0xFF86EFAC) : const Color(0xFF15803D);
        icon = Icons.check_circle_outline;
      case RequestStatus.cancelled:
        bg = isDark
            ? AppColors.surfaceVariantDark
            : AppColors.surfaceVariantLight;
        fg = isDark
            ? AppColors.textSecondaryDark
            : AppColors.textSecondaryLight;
        icon = Icons.cancel_outlined;
    }

    return Semantics(
      label: 'Status: ${status.label}',
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 10,
          vertical: compact ? 3 : 5,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: compact ? 12 : 14, color: fg),
            const SizedBox(width: 4),
            Text(
              status.label,
              style: TextStyle(
                color: fg,
                fontSize: compact ? 11 : 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
