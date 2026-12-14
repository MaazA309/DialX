import 'package:flutter/material.dart';
import '../services/contact_repository.dart';
import '../services/dialer_service.dart';
import '../services/history_repository.dart';
import '../theme/theme_controller.dart';
import 'contacts_screen.dart';
import 'dialer_screen.dart';
import 'history_screen.dart';

class HomeShell extends StatefulWidget {
  final ContactRepository repository;
  final HistoryRepository history;

  const HomeShell({
    super.key,
    required this.repository,
    required this.history,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  /// Shared by all three screens. Opens the native dialer and, if that
  /// worked, records the number in the Recent list.
  Future<void> _openDialer(String number) async {
    final opened = await DialerService.openDialer(number);
    if (opened) {
      widget.history.record(number);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the phone app')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild everything below when the theme changes.
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) {
        final screens = [
          DialerScreen(repository: widget.repository, onCall: _openDialer),
          ContactsScreen(repository: widget.repository, onCall: _openDialer),
          HistoryScreen(
            repository: widget.repository,
            history: widget.history,
            onCall: _openDialer,
          ),
        ];

        return Scaffold(
          body: SafeArea(
            child: IndexedStack(index: _index, children: screens),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.dialpad_outlined),
                selectedIcon: Icon(Icons.dialpad),
                label: 'Dialer',
              ),
              NavigationDestination(
                icon: Icon(Icons.people_outline),
                selectedIcon: Icon(Icons.people),
                label: 'Contacts',
              ),
              NavigationDestination(
                icon: Icon(Icons.history),
                label: 'Recent',
              ),
            ],
          ),
        );
      },
    );
  }
}