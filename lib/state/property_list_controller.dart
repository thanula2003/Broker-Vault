import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/models/property.dart';
import '../data/models/property_filter.dart';
import '../data/repositories/property_repository.dart';

/// Holds the listings shown on a list screen (home or favorites):
/// search text, filters, sort and infinite-scroll pagination.
class PropertyListController extends ChangeNotifier {
  PropertyListController({
    required this.repo,
    required this.userUid,
    bool favoritesOnly = false,
  }) : _filter = PropertyFilter(favoritesOnly: favoritesOnly);

  final PropertyRepository repo;
  final String userUid;
  static const _pageSize = 20;

  PropertyFilter _filter;
  final List<Property> _items = [];
  bool _loading = false;
  bool _hasMore = true;
  Object? _error;
  Timer? _debounce;
  int _requestId = 0;

  PropertyFilter get filter => _filter;
  List<Property> get items => List.unmodifiable(_items);
  bool get loading => _loading;
  bool get hasMore => _hasMore;
  Object? get error => _error;
  bool get isEmpty => !_loading && _items.isEmpty;

  Future<void> refresh() async {
    _items.clear();
    _hasMore = true;
    _error = null;
    await loadMore(force: true);
  }

  Future<void> loadMore({bool force = false}) async {
    if (!force && (_loading || !_hasMore)) return;
    final req = ++_requestId;
    _loading = true;
    notifyListeners();
    try {
      final page = await repo.fetch(
        userUid: userUid,
        filter: _filter,
        limit: _pageSize,
        offset: _items.length,
      );
      if (req != _requestId) return; // a newer search replaced this one
      _items.addAll(page);
      _hasMore = page.length == _pageSize;
    } catch (e) {
      if (req == _requestId) _error = e;
    } finally {
      if (req == _requestId) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  void setQuery(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _filter = _filter.copyWith(query: q);
      refresh();
    });
  }

  void applyFilter(PropertyFilter f) {
    _filter = f.copyWith(
      query: _filter.query,
      favoritesOnly: _filter.favoritesOnly,
      // An exact type chosen in the sheet replaces the group chip.
      propertyGroup: f.propertyType != null ? () => null : null,
    );
    refresh();
  }

  /// Quick chip on the home screen (null = All).
  void setPropertyGroup(String? group) {
    _filter = _filter.copyWith(propertyGroup: () => group, propertyType: () => null);
    refresh();
  }

  Future<void> toggleFavorite(Property p) async {
    final value = !p.isFavorite;
    await repo.setFavorite(p.id, value);
    final i = _items.indexWhere((e) => e.id == p.id);
    if (i == -1) return;
    if (_filter.favoritesOnly && !value) {
      _items.removeAt(i);
    } else {
      _items[i] = _items[i].copyWith(isFavorite: value);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
