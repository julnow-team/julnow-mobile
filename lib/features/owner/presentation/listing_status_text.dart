import 'package:flutter/material.dart';

import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/theme/app_colors.dart';

// The statuses the list can be filtered by
const listingStatuses = [
  'PENDING_REVIEW',
  'ACTIVE',
  'CHANGES_REQUESTED',
  'REJECTED',
  'PAUSED',
];

String listingStatusText(AppLocalizations t, String status) {
  return switch (status) {
    'PENDING_REVIEW' => t.listingInReview,
    'ACTIVE' => t.listingLive,
    'CHANGES_REQUESTED' => t.listingChanges,
    'REJECTED' => t.listingRejected,
    'PAUSED' => t.listingPaused,
    _ => status,
  };
}

Color listingStatusColor(String status) {
  return switch (status) {
    'PENDING_REVIEW' => AppColors.primary,
    'ACTIVE' => AppColors.success,
    'CHANGES_REQUESTED' => AppColors.warning,
    'REJECTED' => AppColors.danger,
    _ => AppColors.border,
  };
}
