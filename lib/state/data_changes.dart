import 'package:flutter/foundation.dart';

/// App-wide "something changed" signal. Any screen that adds, edits or deletes
/// a property (or toggles a favorite) calls [notify]; list screens listen and
/// refresh — except the one that caused the change ([source]).
class DataChanges extends ChangeNotifier {
  Object? _source;
  Object? get source => _source;

  void notify({Object? source}) {
    _source = source;
    notifyListeners();
  }
}
