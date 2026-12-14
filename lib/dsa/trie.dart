class _TrieNode {
  /// One child per letter/digit that can follow this node.
  final Map<String, _TrieNode> children = {};

  /// IDs of the contacts whose word ends exactly at this node.
  final Set<String> ids = {};
}

/// Prefix tree. Words are stored one character per node, and each word's
/// last node remembers which contact (id) it belongs to.
class Trie {
  final _TrieNode _root = _TrieNode();

  /// Adds [word] and links it to [id].
  void insert(String word, String id) {
    var node = _root;
    for (final ch in word.toLowerCase().split('')) {
      node = node.children.putIfAbsent(ch, () => _TrieNode());
    }
    node.ids.add(id);
  }

  /// Unlinks [id] from [word] and deletes nodes that are no longer needed.
  void remove(String word, String id) {
    final chars = word.toLowerCase().split('');
    final path = <_TrieNode>[_root];
    var node = _root;
    for (final ch in chars) {
      final next = node.children[ch];
      if (next == null) return; // word was never stored
      path.add(next);
      node = next;
    }
    node.ids.remove(id);

    // Prune empty nodes from the bottom up.
    for (var i = chars.length; i > 0; i--) {
      final current = path[i];
      if (current.ids.isEmpty && current.children.isEmpty) {
        path[i - 1].children.remove(chars[i - 1]);
      } else {
        break;
      }
    }
  }

  /// Returns the IDs of every stored word that starts with [prefix].
  Set<String> searchPrefix(String prefix) {
    var node = _root;
    for (final ch in prefix.toLowerCase().split('')) {
      final next = node.children[ch];
      if (next == null) return {};
      node = next;
    }
    final result = <String>{};
    _collect(node, result);
    return result;
  }

  /// Collects IDs from [node] and everything below it.
  void _collect(_TrieNode node, Set<String> out) {
    out.addAll(node.ids);
    for (final child in node.children.values) {
      _collect(child, out);
    }
  }
}