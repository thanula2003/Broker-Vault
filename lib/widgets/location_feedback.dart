import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../services/location_service.dart';

/// Shows a location error with a "Settings" shortcut when it can help.
void showLocationError(BuildContext context, LocationException e) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(e.message),
        action: e.fix == null
            ? null
            : SnackBarAction(
                label: 'Settings',
                textColor: AppColors.goldp,
                onPressed: () => LocationService.openFix(e.fix!),
              ),
      ),
    );
}
