import 'package:flutter/foundation.dart';
import '../dsa/hash_table.dart';
import '../dsa/stack.dart';
import '../dsa/trie.dart';
import '../models/contact.dart';
import '../models/sort_mode.dart';
import 'storage_service.dart';

/// The "brain" for contacts. Screens talk to this class. It uses:
///  - a hash table to store and look up contacts by phone number
///  - two tries (names and numbers) for prefix search
///  - a stack to undo deleted contacts
class ContactRepository extends ChangeNotifier {
  final StorageService _storage = StorageService();
  final HashTable<Contact> _contacts = HashTable<Contact>();
  final Trie _nameTrie = Trie();
  final Trie _numberTrie = Trie();
  final DsaStack<Contact> _deleted = DsaStack<Contact>();
  SortMode _sortMode = SortMode.nameAsc;
  bool _loaded = false;

  bool get isLoaded => _loaded;
  int get count => _contacts.length;
  bool get canUndo => !_deleted.isEmpty;
  int get undoCount => _deleted.length;
  SortMode get sortMode => _sortMode;

  Future<void> load() async {
    final saved = await _storage.loadContacts();
    for (final c in saved) {
      _contacts.put(c.number, c);
      _index(c);
    }
    _sortMode = await _storage.loadSortMode();
    _loaded = true;
    notifyListeners();
  }

  /// Changes how the list is ordered and remembers the choice.
  Future<void> setSortMode(SortMode mode) async {
    if (mode == _sortMode) return;
    _sortMode = mode;
    notifyListeners();
    await _storage.saveSortMode(mode);
  }

  /// All contacts: favorites first, then in the chosen sort order.
  List<Contact> get allContacts {
    final list = _contacts.values;
    _sortContacts(list);
    return list;
  }

  Contact? findByNumber(String number) =>
      _contacts.get(Contact.normalize(number));

  /// Searches by name (each word is a prefix) or by number (prefix).
  List<Contact> search(String query) {
    final q = query.trim();
    if (q.isEmpty) return allContacts;

    Set<String> keys;
    final normalized = Contact.normalize(q);
    if (RegExp(r'^\+?[0-9*#]+$').hasMatch(normalized)) {
      keys = _numberTrie.searchPrefix(normalized);
    } else {
      Set<String>? result;
      for (final word in _words(q)) {
        final found = _nameTrie.searchPrefix(word);
        result = result == null ? found : result.intersection(found);
        if (result.isEmpty) break;
      }
      keys = result ?? {};
    }

    final matches = <Contact>[];
    for (final key in keys) {
      final c = _contacts.get(key);
      if (c != null) matches.add(c);
    }
    _sortContacts(matches);
    return matches;
  }

  /// Returns an error message, or null if the contact was added.
  String? addContact(String name, String number) {
    final error = _validate(name, number);
    if (error != null) return error;
    final key = Contact.normalize(number);
    if (_contacts.containsKey(key)) return 'This number is already saved';
    final contact = Contact(
      name: name.trim(),
      number: key,
      addedAt: DateTime.now().millisecondsSinceEpoch,
    );
    _contacts.put(key, contact);
    _index(contact);
    _persist();
    notifyListeners();
    return null;
  }

  /// Returns an error message, or null if the contact was updated.
  /// The favorite star and the date added are kept.
  String? updateContact(Contact original, String name, String number) {
    final error = _validate(name, number);
    if (error != null) return error;
    final newKey = Contact.normalize(number);
    if (newKey != original.number && _contacts.containsKey(newKey)) {
      return 'This number is already saved';
    }
    _contacts.remove(original.number);
    _unindex(original);
    final updated = original.copyWith(name: name.trim(), number: newKey);
    _contacts.put(newKey, updated);
    _index(updated);
    _persist();
    notifyListeners();
    return null;
  }

  /// Stars or un-stars a contact. Favorites are shown at the top.
  void toggleFavorite(Contact contact) {
    final current = _contacts.get(contact.number);
    if (current == null) return;
    // Same number, so the trie index stays valid; only the stored object
    // changes. put() replaces the value when the key already exists.
    _contacts.put(
      current.number,
      current.copyWith(isFavorite: !current.isFavorite),
    );
    _persist();
    notifyListeners();
  }

  /// Removes a contact, pushes it onto the undo stack, and returns it
  /// (or null if it didn't exist).
  Contact? deleteContact(String number) {
    final removed = _contacts.remove(number);
    if (removed != null) {
      _unindex(removed);
      _deleted.push(removed);
      _persist();
      notifyListeners();
    }
    return removed;
  }

  /// Restores the most recently deleted contact (last in, first out).
  /// Returns the restored contact, or null if there was nothing to restore.
  Contact? undoDelete() {
    while (!_deleted.isEmpty) {
      final contact = _deleted.pop()!;
      // Skip it if the same number was added again in the meantime.
      if (_contacts.containsKey(contact.number)) continue;
      _contacts.put(contact.number, contact);
      _index(contact);
      _persist();
      notifyListeners();
      return contact;
    }
    notifyListeners(); // the undo count may have changed
    return null;
  }

  // ---- search index helpers ----

  void _index(Contact c) {
    _numberTrie.insert(c.number, c.number);
    for (final word in _words(c.name)) {
      _nameTrie.insert(word, c.number);
    }
  }

  void _unindex(Contact c) {
    _numberTrie.remove(c.number, c.number);
    for (final word in _words(c.name)) {
      _nameTrie.remove(word, c.number);
    }
  }

  List<String> _words(String text) => text
      .toLowerCase()
      .split(RegExp(r'[\s\-_.]+'))
      .where((w) => w.isNotEmpty)
      .toList();

  /// Favorites first, then the order chosen in [_sortMode].
  void _sortContacts(List<Contact> list) {
    list.sort((a, b) {
      if (a.isFavorite != b.isFavorite) return a.isFavorite ? -1 : 1;
      switch (_sortMode) {
        case SortMode.nameAsc:
          return _byName(a, b);
        case SortMode.nameDesc:
          return _byName(b, a);
        case SortMode.newestFirst:
          final byDate = b.addedAt.compareTo(a.addedAt);
          return byDate != 0 ? byDate : _byName(a, b);
      }
    });
  }

  int _byName(Contact a, Contact b) =>
      a.name.toLowerCase().compareTo(b.name.toLowerCase());

  String? _validate(String name, String number) {
    if (name.trim().isEmpty) return 'Please enter a name';
    final key = Contact.normalize(number);
    if (key.isEmpty) return 'Please enter a number';
    if (!RegExp(r'^\+?[0-9*#]{3,20}$').hasMatch(key)) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  void _persist() {
    _storage.saveContacts(_contacts.values);
  }
}