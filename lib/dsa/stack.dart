/// LIFO stack: the last item pushed is the first one popped.
/// Named DsaStack because Flutter already has a widget called Stack.
///
/// The top of the stack is the END of the internal list, so both push
/// and pop only touch the last position and never shift other items.
class DsaStack<T> {
  final List<T> _items = [];

  int get length => _items.length;
  bool get isEmpty => _items.isEmpty;

  /// Puts [value] on top. O(1) (amortized).
  void push(T value) => _items.add(value);

  /// Removes and returns the top item, or null if the stack is empty. O(1).
  T? pop() {
    if (_items.isEmpty) return null;
    return _items.removeLast();
  }

  /// Looks at the top item without removing it. O(1).
  T? peek() => _items.isEmpty ? null : _items.last;

  void clear() => _items.clear();
}