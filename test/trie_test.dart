import 'package:flutter_test/flutter_test.dart';
import 'package:dialx/dsa/trie.dart';

void main() {
  test('prefix search finds matching words', () {
    final t = Trie();
    t.insert('ali', 'id1');
    t.insert('alice', 'id2');
    t.insert('bob', 'id3');
    expect(t.searchPrefix('al'), {'id1', 'id2'});
    expect(t.searchPrefix('ali'), {'id1', 'id2'});
    expect(t.searchPrefix('alic'), {'id2'});
    expect(t.searchPrefix('b'), {'id3'});
    expect(t.searchPrefix('z'), isEmpty);
  });

  test('search is case-insensitive', () {
    final t = Trie();
    t.insert('Ali', 'id1');
    expect(t.searchPrefix('ALI'), {'id1'});
  });

  test('remove deletes only the given id', () {
    final t = Trie();
    t.insert('ali', 'id1');
    t.insert('ali', 'id2');
    t.remove('ali', 'id1');
    expect(t.searchPrefix('ali'), {'id2'});
    t.remove('ali', 'id2');
    expect(t.searchPrefix('a'), isEmpty);
  });

  test('removing a word keeps longer words that share its prefix', () {
    final t = Trie();
    t.insert('ali', 'id1');
    t.insert('alice', 'id2');
    t.remove('ali', 'id1');
    expect(t.searchPrefix('al'), {'id2'});
  });
}