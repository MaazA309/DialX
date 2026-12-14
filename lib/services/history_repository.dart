import 'package:flutter/foundation.dart';
import '../dsa/linked_list.dart';
import '../models/contact.dart';
import '../models/history_entry.dart';
import 'storage_service.dart';

/// Keeps the Recent list in a singly linked list (newest first).
class HistoryRepository extends ChangeNotifier {
  static const int maxEntries = 50;

  final StorageService _storage = StorageService();
  final SinglyLinkedList<HistoryEntry> _list = SinglyLinkedList<HistoryEntry>();
  bool _loaded = false;

  bool get isLoaded => _loaded;
  bool get isEmpty => _list.isEmpty;

  /// All entries, newest first.
  List<HistoryEntry> get entries => _list.toList();

  Future<void> load() async {
    final saved = await _storage.loadHistory(); // stored newest first
    for (final entry in saved) {
      _list.addLast(entry);
    }
    _loaded = true;
    notifyListeners();
  }

  /// Call this when the native dialer was opened for [number].
  void record(String number) {
    final key = Contact.normalize(number);
    if (key.isEmpty) return;

    _list.addFirst(HistoryEntry(number: key, time: DateTime.now()));
    while (_list.length > maxEntries) {
      _list.removeLast();
    }
    _persist();
    notifyListeners();
  }

  void clear() {
    _list.clear();
    _persist();
    notifyListeners();
  }

  void _persist() {
    _storage.saveHistory(_list.toList());
  }
}