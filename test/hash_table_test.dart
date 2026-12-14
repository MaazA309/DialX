import 'package:flutter_test/flutter_test.dart';
import 'package:dialx/dsa/hash_table.dart';

void main() {
  test('put and get', () {
    final t = HashTable<String>();
    t.put('0300', 'Ali');
    expect(t.get('0300'), 'Ali');
    expect(t.get('9999'), isNull);
  });

  test('putting the same key replaces the value', () {
    final t = HashTable<String>();
    t.put('0300', 'Ali');
    t.put('0300', 'Ahmed');
    expect(t.get('0300'), 'Ahmed');
    expect(t.length, 1);
  });

  test('remove', () {
    final t = HashTable<String>();
    t.put('0300', 'Ali');
    expect(t.remove('0300'), 'Ali');
    expect(t.get('0300'), isNull);
    expect(t.length, 0);
    expect(t.remove('0300'), isNull);
  });

  test('many inserts force collisions and resizing', () {
    final t = HashTable<int>();
    for (var i = 0; i < 500; i++) {
      t.put('03$i', i);
    }
    expect(t.length, 500);
    for (var i = 0; i < 500; i++) {
      expect(t.get('03$i'), i);
    }
    for (var i = 0; i < 250; i++) {
      t.remove('03$i');
    }
    expect(t.length, 250);
    expect(t.get('03100'), isNull);
    expect(t.get('03400'), 400);
  });
}