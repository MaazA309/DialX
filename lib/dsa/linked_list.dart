class _Node<T> {
  final T value;
  _Node<T>? next;

  _Node(this.value);
}

/// Singly linked list: every node points only to the next node.
/// We keep a head pointer (first node) and a tail pointer (last node).
class SinglyLinkedList<T> {
  _Node<T>? _head;
  _Node<T>? _tail;
  int _length = 0;

  int get length => _length;
  bool get isEmpty => _length == 0;

  /// Adds at the front. O(1).
  void addFirst(T value) {
    final node = _Node<T>(value);
    node.next = _head;
    _head = node;
    _tail ??= node; // first item is also the last item
    _length++;
  }

  /// Adds at the end. O(1) because we keep a tail pointer.
  void addLast(T value) {
    final node = _Node<T>(value);
    if (_head == null) {
      _head = node;
      _tail = node;
    } else {
      _tail!.next = node;
      _tail = node;
    }
    _length++;
  }

  /// Removes and returns the last item, or null if empty.
  /// O(n): a singly linked list has no back pointer, so we walk from the
  /// head to find the node just before the tail.
  T? removeLast() {
    final head = _head;
    if (head == null) return null;

    if (head.next == null) {
      _head = null;
      _tail = null;
      _length = 0;
      return head.value;
    }

    var node = head;
    while (node.next!.next != null) {
      node = node.next!;
    }
    final value = node.next!.value;
    node.next = null;
    _tail = node;
    _length--;
    return value;
  }

  void clear() {
    _head = null;
    _tail = null;
    _length = 0;
  }

  /// Walks the whole list from head to tail. O(n).
  List<T> toList() {
    final result = <T>[];
    var node = _head;
    while (node != null) {
      result.add(node.value);
      node = node.next;
    }
    return result;
  }
}