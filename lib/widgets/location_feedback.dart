import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../l10n/l10n_ext.dart';
import '../services/location_service.dart';

/// Shows a location error with a "Settings" shortcut when it can help.
void showLocationError(BuildContext context, LocationException e) {
  final l = context.l10n;
  final message = switch (e.problem) {
    LocationProblem.gpsOff => l.locGpsOff,
    LocationProblem.denied => l.locDenied,
    LocationProblem.blocked => l.locBlocked,
    LocationProblem.noFix => l.locNoFix,
  };
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: e.fix == null
            ? null
            : SnackBarAction(
                label: l.settings,
                textColor: AppColors.goldp,
                onPressed: () => LocationService.openFix(e.fix!),
              ),
      ),
    );
}
