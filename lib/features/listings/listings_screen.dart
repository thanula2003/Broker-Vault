import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/theme/app_colors.dart';
import '../../data/repositories/property_repository.dart';
import '../../state/data_changes.dart';
import '../../state/property_list_controller.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/common.dart';
import '../property/property_details_screen.dart';
import 'filter_sheet.dart';
import 'property_card.dart';

/// Used for both the main Listings tab and the Favorites tab.
class ListingsScreen extends StatefulWidget {
  const ListingsScreen({super.key, required this.userUid, this.favoritesOnly = false});

  final String userUid;
  final bool favoritesOnly;

  @override
  State<ListingsScreen> createState() => _ListingsScreenState();
}

class _ListingsScreenState extends State<ListingsScreen> with AutomaticKeepAliveClientMixin {
  late final PropertyListController _ctrl;
  late final DataChanges _changes;
  final _scroll = ScrollController();
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ctrl = PropertyListController(
      repo: context.read<PropertyRepository>(),
      userUid: widget.userUid,
      favoritesOnly: widget.favoritesOnly,
    )..refresh();
    _changes = context.read<DataChanges>()..addListener(_onDataChanged);
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 600) _ctrl.loadMore();
    });
  }

  void _onDataChanged() {
    if (_changes.source != _ctrl) _ctrl.refresh();
  }

  @override
  void dispose() {
    _changes.removeListener(_onDataChanged);
    _ctrl.dispose();
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  bool get wantKeepAlive => true;

  Future<void> _openFilters() async {
    final result = await showFilterSheet(context, _ctrl.filter);
    if (result != null) _ctrl.applyFilter(result);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ChangeNotifierProvider.value(
      value: _ctrl,
      child: Consumer<PropertyListController>(
        builder: (context, c, _) => RefreshIndicator(
          color: AppColors.g,
          onRefresh: c.refresh,
          child: CustomScrollView(
            controller: _scroll,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              _header(c),
              if (!widget.favoritesOnly) _typeChips(c),
              ..._body(c),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(PropertyListController c) {
    final active = c.filter.activeCount;
    return SliverAppBar(
      pinned: true,
      expandedHeight: 150,
      toolbarHeight: 64,
      title: widget.favoritesOnly
          ? const Text('Favorites')
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const AppMark(size: 30),
                ),
                const SizedBox(width: 10),
                const Text(AppConstants.appName),
              ],
            ),
      flexibleSpace: const FlexibleSpaceBar(
        background: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.gdk, AppColors.g],
            ),
          ),
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(72),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _search,
                  onChanged: c.setQuery,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search title, city, owner, phone…',
                    prefixIcon: const Icon(Icons.search_rounded, color: AppColors.g),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close_rounded, color: AppColors.muted),
                            onPressed: () {
                              _search.clear();
                              c.setQuery('');
                            },
                          ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppColors.radius),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Badge(
                isLabelVisible: active > 0,
                label: Text('$active'),
                backgroundColor: AppColors.gold,
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppColors.radius),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppColors.radius),
                    onTap: _openFilters,
                    child: const SizedBox(
                      width: 52,
                      height: 52,
                      child: Icon(Icons.tune_rounded, color: AppColors.g),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _typeChips(PropertyListController c) {
    final entries = <String?, String>{null: 'All', ...AppConstants.propertyGroups};
    return SliverToBoxAdapter(
      child: SizedBox(
        height: 56,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          children: [
            for (final e in entries.entries)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(e.value),
                  selected: e.key == null
                      ? (c.filter.propertyGroup == null && c.filter.propertyType == null)
                      : c.filter.propertyGroup == e.key,
                  showCheckmark: false,
                  onSelected: (_) => c.setPropertyGroup(e.key),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _body(PropertyListController c) {
    if (c.items.isEmpty && c.loading) {
      return const [
        SliverFillRemaining(child: Center(child: CircularProgressIndicator(color: AppColors.g))),
      ];
    }
    if (c.error != null && c.items.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Something went wrong',
            message: 'Could not load listings.',
            action: OutlinedButton(onPressed: c.refresh, child: const Text('Try again')),
          ),
        ),
      ];
    }
    if (c.isEmpty) {
      final searching = c.filter.query.isNotEmpty || c.filter.activeCount > 0;
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: EmptyState(
            icon: widget.favoritesOnly
                ? Icons.favorite_border_rounded
                : (searching ? Icons.search_off_rounded : Icons.home_work_outlined),
            title: widget.favoritesOnly
                ? 'No favorites yet'
                : (searching ? 'No matching properties' : 'No properties yet'),
            message: widget.favoritesOnly
                ? 'Tap the heart on a listing to keep it here.'
                : (searching
                    ? 'Try a different search or clear the filters.'
                    : 'Tap "Add property" to save your first listing.'),
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        sliver: SliverList.separated(
          itemCount: c.items.length + (c.hasMore ? 1 : 0),
          separatorBuilder: (_, __) => const SizedBox(height: 14),
          itemBuilder: (context, i) {
            if (i >= c.items.length) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator(color: AppColors.g)),
              );
            }
            final p = c.items[i];
            return PropertyCard(
              property: p,
              onFavorite: () async {
                await c.toggleFavorite(p);
                _changes.notify(source: c); // update the other tab only
              },
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => PropertyDetailsScreen(propertyId: p.id)),
              ),
            );
          },
        ),
      ),
    ];
  }
}
