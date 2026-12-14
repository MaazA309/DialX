# DialX

A Flutter Android dialer and contacts app. Dial or save a number, then tap call and the phone's native dialer opens with that number pre-filled.

## Features
- In-app dial pad with a save button
- Contacts: add, edit, delete, with local persistence
- Search by name or number
- Recent history of dialed numbers
- Undo for deleted contacts
- Favorites, colored avatars, alphabet headers, sort options, swipe actions
- Dark and light theme toggle

## Data structures (hand-built)
- Hash table: contact storage and lookup
- Trie: name and number search
- Singly linked list: recent activity
- Stack: undo delete

## Run it
```bash
flutter pub get
flutter run
```

## Tech
- Flutter / Dart
- Android only