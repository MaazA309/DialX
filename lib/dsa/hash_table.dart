/// One item in a bucket. Entries in the same bucket form a singly
/// linked chain through [next]. This is how collisions are handled.
class _Entry<V> {
  final String key;
  V value;
  _Entry<V>? next;

  _Entry(this.key, this.value);
}

/// Hash table with separate chaining.
/// Keys are Strings (phone numbers in DialX).
class HashTable<V> {
  List<_Entry<V>?> _buckets;
  int _size = 0;
  static const double _maxLoadFactor = 0.75;

  HashTable({int capacity = 16})
      : _buckets = List<_Entry<V>?>.filled(capacity, null);

  int get length => _size;
  bool get isEmpty => _size == 0;

  /// djb2 hash function: turns a string into a bucket index.
  int _hash(String key, int capacity) {
    int hash = 5381;
    for (final unit in key.codeUnits) {
      hash = ((hash * 33) + unit) & 0x7FFFFFFF;
    }
    return hash % capacity;
  }

  _Entry<V>? _find(String key) {
    var node = _buckets[_hash(key, _buckets.length)];
    while (node != null) {
      if (node.key == key) return node;
      node = node.next;
    }
    return null;
  }

  V? get(String key) => _find(key)?.value;

  bool containsKey(String key) => _find(key) != null;

  /// Adds a new key, or replaces the value if the key already exists.
  void put(String key, V value) {
    final existing = _find(key);
    if (existing != null) {
      existing.value = value;
      return;
    }
    final index = _hash(key, _buckets.length);
    final entry = _Entry<V>(key, value);
    entry.next = _buckets[index]; // insert at the head of the chain
    _buckets[index] = entry;
    _size++;
    if (_size / _buckets.length > _maxLoadFactor) _resize();
  }

  /// Removes a key and returns its value (or null if it wasn't there).
  V? remove(String key) {
    final index = _hash(key, _buckets.length);
    _Entry<V>? prev;
    var node = _buckets[index];
    while (node != null) {
      if (node.key == key) {
        if (prev == null) {
          _buckets[index] = node.next;
        } else {
          prev.next = node.next;
        }
        _size--;
        return node.value;
      }
      prev = node;
      node = node.next;
    }
    return null;
  }

  /// Doubles the number of buckets and re-inserts every entry,
  /// which keeps the chains short.
  void _resize() {
    final old = _buckets;
    final newCapacity = old.length * 2;
    _buckets = List<_Entry<V>?>.filled(newCapacity, null);
    for (var node in old) {
      while (node != null) {
        final next = node.next;
        final index = _hash(node.key, newCapacity);
        node.next = _buckets[index];
        _buckets[index] = node;
        node = next;
      }
    }
  }

  /// All stored values (in no particular order).
  List<V> get values {
    final result = <V>[];
    for (var node in _buckets) {
      while (node != null) {
        result.add(node.value);
        node = node.next;
      }
    }
    return result;
  }
}