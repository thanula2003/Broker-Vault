import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_colors.dart';
import '../l10n/l10n_ext.dart';
import '../state/locale_controller.dart';

/// Three pills (English | සිංහල | தமிழ்) for the login screen (sits on green).
class LanguagePills extends StatelessWidget {
  const LanguagePills({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<LocaleController>();
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .16),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final e in LocaleController.languages.entries)
            GestureDetector(
              onTap: () => ctrl.setLanguage(e.key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: ctrl.code == e.key ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(26),
                ),
                child: Text(
                  e.value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: ctrl.code == e.key ? AppColors.gdk : Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Bottom sheet to change the language (used from Profile).
Future<void> showLanguageSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: AppColors.white,
    builder: (ctx) {
      final ctrl = ctx.read<LocaleController>();
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(ctx.l10n.chooseLanguage, style: Theme.of(ctx).textTheme.titleLarge),
            ),
            for (final e in LocaleController.languages.entries)
              ListTile(
                title: Text(e.value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                trailing: ctrl.code == e.key
                    ? const Icon(Icons.check_circle_rounded, color: AppColors.g)
                    : const Icon(Icons.circle_outlined, color: AppColors.muted),
                onTap: () {
                  ctrl.setLanguage(e.key);
                  Navigator.pop(ctx);
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
}
