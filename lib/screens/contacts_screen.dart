import 'package:flutter/material.dart';
import '../models/contact.dart';
import '../models/sort_mode.dart';
import '../services/contact_repository.dart';
import '../theme/app_theme.dart';
import '../theme/theme_controller.dart';
import '../widgets/contact_avatar.dart';
import 'contact_form_sheet.dart';

class ContactsScreen extends StatefulWidget {
  final ContactRepository repository;
  final Future<void> Function(String number) onCall;

  const ContactsScreen({
    super.key,
    required this.repository,
    required this.onCall,
  });

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  static const _favoritesLabel = 'Favorites';

  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  ContactRepository get repository => widget.repository;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _call(BuildContext context, Contact c) async {
    await widget.onCall(c.number);
  }

  void _undo() {
    final restored = repository.undoDelete();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            restored == null ? 'Nothing to undo' : '${restored.name} restored',
          ),
        ),
      );
  }

  /// Deletes the contact and shows a message with an UNDO button.
  /// Used by both the swipe gesture and the ⋮ menu.
  void _deleteWithUndo(Contact c) {
    final messenger = ScaffoldMessenger.of(context);
    repository.deleteContact(c.number);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${c.name} deleted'),
          action: SnackBarAction(label: 'UNDO', onPressed: _undo),
        ),
      );
  }

  Future<void> _confirmDelete(BuildContext context, Contact c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete contact?'),
        content: Text('Remove ${c.name} (${c.number})?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    _deleteWithUndo(c);
  }

  /// First letter of the name, or '#' for digits and symbols.
  String _letterOf(String name) {
    if (name.isEmpty) return '#';
    final first = name[0].toUpperCase();
    final isLetter = RegExp(r'\p{L}', unicode: true).hasMatch(first);
    return isLetter ? first : '#';
  }

  /// Turns the sorted contact list into a list of section titles (Strings)
  /// and contacts. Favorites come first, then one section per letter.
  List<Object> _withHeaders(List<Contact> contacts) {
    final items = <Object>[];
    String? currentHeader;
    for (final c in contacts) {
      final header = c.isFavorite ? _favoritesLabel : _letterOf(c.name);
      if (header != currentHeader) {
        items.add(header);
        currentHeader = header;
      }
      items.add(c);
    }
    return items;
  }

  Widget _header(String label) {
    final isFavorites = label == _favoritesLabel;
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 14, 24, 4),
      child: Row(
        children: [
          if (isFavorites)
            const Padding(
              padding: EdgeInsets.only(right: 6),
              child: Icon(Icons.star, size: 14, color: Colors.amber),
            ),
          Text(
            isFavorites ? 'FAVORITES' : label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: AppColors.accent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sortButton() {
    return PopupMenuButton<SortMode>(
      tooltip: 'Sort',
      icon: const Icon(Icons.sort),
      color: AppColors.surfaceHigh,
      onSelected: repository.setSortMode,
      itemBuilder: (_) => [
        for (final mode in SortMode.values)
          CheckedPopupMenuItem<SortMode>(
            value: mode,
            checked: mode == repository.sortMode,
            child: Text(mode.label),
          ),
      ],
    );
  }

  Widget _themeButton() {
    final isDark = themeController.isDark;
    return IconButton(
      tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
      icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
      onPressed: themeController.toggle,
    );
  }

  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _query = value),
        decoration: InputDecoration(
          hintText: 'Search by name or number',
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

  /// The colored strip revealed behind a card while it is being swiped.
  Widget _swipeBackground(IconData icon, Color color, Alignment alignment) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      alignment: alignment,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Icon(icon, color: Colors.white, size: 26),
    );
  }

  Widget _card(BuildContext context, Contact c) {
    return Dismissible(
      key: ValueKey(c.number),
      // Swipe right: call.
      background: _swipeBackground(
        Icons.call,
        AppColors.call,
        Alignment.centerLeft,
      ),
      // Swipe left: delete.
      secondaryBackground: _swipeBackground(
        Icons.delete_outline,
        AppColors.danger,
        Alignment.centerRight,
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          await _call(context, c);
          return false; // keep the card; we only wanted to open the dialer
        }
        return true; // swipe left: let the card be dismissed
      },
      onDismissed: (_) => _deleteWithUndo(c),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            contentPadding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
            leading: ContactAvatar(name: c.name),
            title: Row(
              children: [
                Flexible(
                  child: Text(
                    c.name,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                if (c.isFavorite)
                  const Padding(
                    padding: EdgeInsets.only(left: 6),
                    child: Icon(Icons.star, size: 16, color: Colors.amber),
                  ),
              ],
            ),
            subtitle: Text(
              c.number,
              style: TextStyle(color: AppColors.textSecondary),
            ),
            onTap: () => _call(context, c),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.call, color: AppColors.call),
                  onPressed: () => _call(context, c),
                ),
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, color: AppColors.textSecondary),
                  color: AppColors.surfaceHigh,
                  onSelected: (value) {
                    if (value == 'favorite') {
                      repository.toggleFavorite(c);
                    } else if (value == 'edit') {
                      showContactForm(context, repository, existing: c);
                    } else if (value == 'delete') {
                      _confirmDelete(context, c);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'favorite',
                      child: Text(
                        c.isFavorite
                            ? 'Remove from favorites'
                            : 'Add to favorites',
                      ),
                    ),
                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    const PopupMenuItem(
                        value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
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
            searching ? Icons.search_off : Icons.people_outline,
            size: 64,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 12),
          Text(
            searching ? 'No matches found' : 'No contacts yet',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            searching
                ? 'Try a different name or number'
                : 'Tap the + button to add one',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        onPressed: () => showContactForm(context, repository),
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        child: const Icon(Icons.person_add_alt_1),
      ),
      body: ListenableBuilder(
        listenable: repository,
        builder: (context, _) {
          if (!repository.isLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          final searching = _query.trim().isNotEmpty;
          final contacts = repository.search(_query);
          // Letter headers only make sense when sorting by name and not
          // while searching; otherwise we show a flat list.
          final grouped =
              !searching && repository.sortMode != SortMode.newestFirst;
          final items =
              grouped ? _withHeaders(contacts) : List<Object>.from(contacts);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 8, 4),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Contacts',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (repository.canUndo)
                      TextButton.icon(
                        onPressed: _undo,
                        icon: const Icon(Icons.undo, size: 18),
                        label: Text('Undo (${repository.undoCount})'),
                      ),
                    _sortButton(),
                    _themeButton(),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                child: Text(
                  searching
                      ? '${contacts.length} found'
                      : '${contacts.length} saved  •  ${repository.sortMode.label}',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
              _searchBar(),
              Expanded(
                child: contacts.isEmpty
                    ? _emptyState(searching)
                    : ListView.builder(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.only(bottom: 90),
                        itemCount: items.length,
                        itemBuilder: (context, i) {
                          final item = items[i];
                          if (item is Contact) return _card(context, item);
                          return _header(item as String);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}