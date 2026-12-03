import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/property_filter.dart';
import '../../l10n/l10n_ext.dart';
import '../../widgets/type_picker.dart';

/// Bottom sheet that returns an updated [PropertyFilter], or null if dismissed.
Future<PropertyFilter?> showFilterSheet(BuildContext context, PropertyFilter current) {
  return showModalBottomSheet<PropertyFilter>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (_) => _FilterSheet(initial: current),
  );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.initial});
  final PropertyFilter initial;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late PropertyFilter f = widget.initial;
  late final _minCtrl = TextEditingController(text: _fmt(widget.initial.minPrice));
  late final _maxCtrl = TextEditingController(text: _fmt(widget.initial.maxPrice));

  static String _fmt(double? v) => v == null ? '' : v.toStringAsFixed(0);
  static double? _parse(String s) => double.tryParse(s.replaceAll(',', '').trim());

  @override
  void dispose() {
    _minCtrl.dispose();
    _maxCtrl.dispose();
    super.dispose();
  }

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 8),
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      );

  Widget _chips(Map<String, String> options, String? selected, ValueChanged<String?> onChanged) {
    // options: key -> already translated label
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final e in options.entries)
          ChoiceChip(
            label: Text(e.value),
            selected: selected == e.key,
            onSelected: (on) => onChanged(on ? e.key : null),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: .85,
        maxChildSize: .95,
        builder: (context, scroll) => Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(color: AppColors.gmid, borderRadius: BorderRadius.circular(4)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 8, 0),
              child: Row(
                children: [
                  Text(l.filterSort, style: Theme.of(context).textTheme.titleLarge),
                  const Spacer(),
                  TextButton(
                    onPressed: () => setState(() {
                      f = f.clearSheetFilters().copyWith(sort: SortOption.newest);
                      _minCtrl.clear();
                      _maxCtrl.clear();
                    }),
                    child: Text(l.reset),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                children: [
                  _section(l.sortBy),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final s in SortOption.values)
                        ChoiceChip(
                          label: Text(l.sort(s)),
                          selected: f.sort == s,
                          onSelected: (_) => setState(() => f = f.copyWith(sort: s)),
                        ),
                    ],
                  ),
                  _section(l.listingTypeL),
                  _chips({for (final k in AppConstants.listingTypes.keys) k: l.listing(k)}, f.listingType,
                      (v) => setState(() => f = f.copyWith(listingType: () => v))),
                  _section(l.propertyTypeL),
                  GroupedTypeChips(
                    selected: f.propertyType,
                    allowDeselect: true,
                    plural: true,
                    onChanged: (v) => setState(() => f = f.copyWith(propertyType: () => v)),
                  ),
                  _section(l.statusL),
                  _chips({for (final k in AppConstants.statuses.keys) k: l.status(k)}, f.status,
                      (v) => setState(() => f = f.copyWith(status: () => v))),
                  _section(l.district),
                  DropdownButtonFormField<String?>(
                    key: ValueKey(f.district), // rebuilds when Reset clears it
                    initialValue: f.district,
                    isExpanded: true,
                    decoration: InputDecoration(hintText: l.anyDistrict),
                    items: [
                      DropdownMenuItem<String?>(value: null, child: Text(l.anyDistrict)),
                      for (final d in AppConstants.districts)
                        DropdownMenuItem<String?>(value: d, child: Text(l.districtName(d))),
                    ],
                    onChanged: (v) => setState(() => f = f.copyWith(district: () => v)),
                  ),
                  _section(l.priceRs),
                  Row(children: [
                    Expanded(
                      child: TextField(
                        controller: _minCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(hintText: l.min),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _maxCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(hintText: l.max),
                      ),
                    ),
                  ]),
                  _section(l.bedrooms),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final n in [1, 2, 3, 4, 5])
                        ChoiceChip(
                          label: Text('$n+'),
                          selected: f.minBedrooms == n,
                          onSelected: (on) =>
                              setState(() => f = f.copyWith(minBedrooms: () => on ? n : null)),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(
                      context,
                      f.copyWith(
                        minPrice: () => _parse(_minCtrl.text),
                        maxPrice: () => _parse(_maxCtrl.text),
                      ),
                    ),
                    child: Text(l.showResults),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
