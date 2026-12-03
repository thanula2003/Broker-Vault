import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme/app_colors.dart';
import '../l10n/l10n_ext.dart';

const _groupIcons = <String, IconData>{
  'residential': Icons.home_outlined,
  'land': Icons.landscape_outlined,
  'commercial': Icons.storefront_outlined,
};

/// All property types as chips, under Residential / Land / Commercial headings.
class GroupedTypeChips extends StatelessWidget {
  const GroupedTypeChips({
    super.key,
    required this.selected,
    required this.onChanged,
    this.allowDeselect = false,
    this.plural = false,
  });

  final String? selected;

  /// Called with the chosen key (or null when deselected, if [allowDeselect]).
  final ValueChanged<String?> onChanged;
  final bool allowDeselect;

  /// Show plural names (used by the filter sheet).
  final bool plural;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final group in AppConstants.typeGroups.entries) ...[
          Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 8),
            child: Row(children: [
              Icon(_groupIcons[group.key], size: 18, color: AppColors.g),
              const SizedBox(width: 6),
              Text(
                l.group(group.key),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.soft,
                  fontSize: 13,
                ),
              ),
            ]),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in group.value.entries)
                ChoiceChip(
                  label: Text(plural ? l.typePlural(t.key) : l.type(t.key)),
                  selected: selected == t.key,
                  showCheckmark: false,
                  onSelected: (on) => onChanged(on ? t.key : (allowDeselect ? null : t.key)),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Bottom sheet to pick one property type. Returns the key, or null if dismissed.
Future<String?> showPropertyTypePicker(BuildContext context, String current) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: .8,
      maxChildSize: .95,
      builder: (ctx, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.gmid,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(ctx.l10n.propertyTypeL, style: Theme.of(ctx).textTheme.titleLarge),
          GroupedTypeChips(
            selected: current,
            onChanged: (k) => Navigator.pop(ctx, k),
          ),
        ],
      ),
    ),
  );
}
