import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../features/claims/data/models/claim_status.dart';

class StatusBadge extends StatelessWidget {
  final ClaimStatus status;
  final bool showFullySettled;
  final bool large;

  const StatusBadge({
    super.key,
    required this.status,
    this.showFullySettled = false,
    this.large = false,
  });

  Color get _backgroundColor {
    switch (status) {
      case ClaimStatus.draft:
        return AppTheme.draftColor.withOpacity(0.1);
      case ClaimStatus.submitted:
        return AppTheme.submittedColor.withOpacity(0.1);
      case ClaimStatus.approved:
        return AppTheme.approvedColor.withOpacity(0.1);
      case ClaimStatus.rejected:
        return AppTheme.rejectedColor.withOpacity(0.1);
      case ClaimStatus.partiallySettled:
        return AppTheme.partiallySettledColor.withOpacity(0.1);
    }
  }

  Color get _textColor {
    switch (status) {
      case ClaimStatus.draft:
        return AppTheme.draftColor;
      case ClaimStatus.submitted:
        return AppTheme.submittedColor;
      case ClaimStatus.approved:
        return AppTheme.approvedColor;
      case ClaimStatus.rejected:
        return AppTheme.rejectedColor;
      case ClaimStatus.partiallySettled:
        return AppTheme.partiallySettledColor;
    }
  }

  IconData get _icon {
    switch (status) {
      case ClaimStatus.draft:
        return Icons.edit_outlined;
      case ClaimStatus.submitted:
        return Icons.send_outlined;
      case ClaimStatus.approved:
        return showFullySettled ? Icons.check_circle : Icons.thumb_up_outlined;
      case ClaimStatus.rejected:
        return Icons.cancel_outlined;
      case ClaimStatus.partiallySettled:
        return Icons.hourglass_empty;
    }
  }

  String get _displayText {
    if (showFullySettled && status == ClaimStatus.approved) {
      return 'Fully Settled';
    }
    return status.displayName;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 16 : 12,
        vertical: large ? 8 : 6,
      ),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(large ? 12 : 8),
        border: Border.all(
          color: _textColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _icon,
            size: large ? 18 : 14,
            color: _textColor,
          ),
          SizedBox(width: large ? 8 : 6),
          Text(
            _displayText,
            style: TextStyle(
              color: _textColor,
              fontSize: large ? 14 : 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
