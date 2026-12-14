import 'package:flutter/material.dart';
import '../models/contact.dart';
import '../models/history_entry.dart';
import '../services/contact_repository.dart';
import '../services/history_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/contact_avatar.dart';
import 'contact_form_sheet.dart';

class HistoryScreen extends StatefulWidget {
  final ContactRepository repository;
  final HistoryRepository history;
  final Future<void> Function(String number) onCall;

  const HistoryScreen({
    super.key,
    required this.repository,
    required this.history,
    required this.onCall,
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  ContactRepository get repository => widget.repository;
  HistoryRepository get history => widget.history;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatTime(DateTime t) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(t.year, t.month, t.day);
    final diff = today.difference(day).inDays;

    final hour12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final minute = t.minute.toString().padLeft(2, '0');
    final suffix = t.hour >= 12 ? 'PM' : 'AM';
    final time = '$hour12:$minute $suffix';

    if (diff == 0) return 'Today, $time';
    if (diff == 1) return 'Yesterday, $time';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${t.day} ${months[t.month - 1]}, $time';
  }

  /// Keeps only the history entries that match the search text.
  List<HistoryEntry> _filter(List<HistoryEntry> entries) {
    final q = _query.trim();
    if (q.isEmpty) return entries;

    final normalized = Contact.normalize(q);
    final isNumberQuery = RegExp(r'^\+?[0-9*#]+$').hasMatch(normalized);

    // Saved contacts whose name or number matches (this uses the tries).
    final matchingContacts =
        repository.search(q).map((c) => c.number).toSet();

    return entries.where((e) {
      if (matchingContacts.contains(e.number)) return true;
      // Numbers that aren't saved contacts can only match by number.
      return isNumberQuery && e.number.startsWith(normalized);
    }).toList();
  }

  Future<void> _confirmClear(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear history?'),
        content: const Text('This removes all recent numbers.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (ok == true) history.clear();
  }

  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _query = value),
        decoration: InputDecoration(
          hintText: 'Search recent by name or number',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _query = '');
                  },
                ),
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _card(BuildContext context, HistoryEntry e) {
    // Hash table lookup: is this number one of our saved contacts?
    final contact = repository.findByNumber(e.number);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
          leading: contact == null
              ? CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.surfaceHigh,
                  child: Icon(
                    Icons.phone_outlined,
                    color: AppColors.textSecondary,
                  ),
                )
              : ContactAvatar(name: contact.name),
          title: Text(
            contact?.name ?? e.number,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            contact == null
                ? _formatTime(e.time)
                : '${e.number}  •  ${_formatTime(e.time)}',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          onTap: () => widget.onCall(e.number),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (contact == null)
                IconButton(
                  tooltip: 'Save contact',
                  icon: const Icon(Icons.person_add_alt_1_outlined,
                      color: AppColors.accent),
                  onPressed: () => showContactForm(
                    context,
                    repository,
                    initialNumber: e.number,
                  ),
                ),
              IconButton(
                icon: const Icon(Icons.call, color: AppColors.call),
                onPressed: () => widget.onCall(e.number),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyState(bool searching) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            searching ? Icons.search_off : Icons.history,
            size: 64,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 12),
          Text(
            searching ? 'No matches found' : 'No history yet',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            searching
                ? 'Try a different name or number'
                : 'Numbers you dial will show up here',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([history, repository]),
      builder: (context, _) {
        if (!history.isLoaded) {
          return const Center(child: CircularProgressIndicator());
        }
        final all = history.entries;
        final searching = _query.trim().isNotEmpty;
        final entries = _filter(all);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 16, 4),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Recent',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  // Hidden while searching so you can't wipe everything
                  // by accident while looking at a filtered list.
                  if (all.isNotEmpty && !searching)
                    TextButton(
                      onPressed: () => _confirmClear(context),
                      child: const Text('Clear'),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
              child: Text(
                searching
                    ? '${entries.length} found'
                    : '${all.length} in history',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            if (all.isNotEmpty) _searchBar(),
            Expanded(
              child: all.isEmpty
                  ? _emptyState(false)
                  : entries.isEmpty
                      ? _emptyState(true)
                      : ListView.builder(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.only(bottom: 16),
                          itemCount: entries.length,
                          itemBuilder: (context, i) =>
                              _card(context, entries[i]),
                        ),
            ),
          ],
        );
      },
    );
  }
}