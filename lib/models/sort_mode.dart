/// The ways the contact list can be ordered.
enum SortMode {
  nameAsc('A to Z'),
  nameDesc('Z to A'),
  newestFirst('Newest first');

  final String label;
  const SortMode(this.label);
}