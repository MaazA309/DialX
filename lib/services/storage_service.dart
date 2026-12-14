import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/contact.dart';
import '../models/history_entry.dart';
import '../models/sort_mode.dart';

/// Saves and loads data on the phone so it survives closing the app.
class StorageService {
  static const _contactsKey = 'dialx_contacts';
  static const _historyKey = 'dialx_history';
  static const _sortKey = 'dialx_sort_mode';

  Future<List<Contact>> loadContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_contactsKey) ?? [];
    final result = <Contact>[];
    for (final item in raw) {
      try {
        result.add(Contact.fromJson(jsonDecode(item) as Map<String, dynamic>));
      } catch (_) {
        // Skip a corrupted entry instead of crashing the app.
      }
    }
    return result;
  }

  Future<void> saveContacts(List<Contact> contacts) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _contactsKey,
      contacts.map((c) => jsonEncode(c.toJson())).toList(),
    );
  }

  Future<List<HistoryEntry>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_historyKey) ?? [];
    final result = <HistoryEntry>[];
    for (final item in raw) {
      try {
        result.add(
          HistoryEntry.fromJson(jsonDecode(item) as Map<String, dynamic>),
        );
      } catch (_) {
        // Skip a corrupted entry instead of crashing the app.
      }
    }
    return result;
  }

  Future<void> saveHistory(List<HistoryEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _historyKey,
      entries.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  Future<SortMode> loadSortMode() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_sortKey);
    return SortMode.values.firstWhere(
      (mode) => mode.name == saved,
      orElse: () => SortMode.nameAsc,
    );
  }

  Future<void> saveSortMode(SortMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sortKey, mode.name);
  }
}