import 'package:flutter_test/flutter_test.dart';
import 'package:dialx/dsa/linked_list.dart';

void main() {
  test('addFirst puts the newest item at the front', () {
    final l = SinglyLinkedList<int>();
    l.addFirst(1);
    l.addFirst(2);
    l.addFirst(3);
    expect(l.toList(), [3, 2, 1]);
    expect(l.length, 3);
  });

  test('addLast appends at the end', () {
    final l = SinglyLinkedList<int>();
    l.addLast(1);
    l.addLast(2);
    l.addFirst(0);
    l.addLast(3);
    expect(l.toList(), [0, 1, 2, 3]);
  });

  test('removeLast removes the oldest item', () {
    final l = SinglyLinkedList<int>();
    l.addFirst(1);
    l.addFirst(2);
    l.addFirst(3);
    expect(l.removeLast(), 1);
    expect(l.toList(), [3, 2]);
    expect(l.removeLast(), 2);
    expect(l.removeLast(), 3);
    expect(l.removeLast(), isNull);
    expect(l.isEmpty, isTrue);
  });

  test('clear empties the list', () {
    final l = SinglyLinkedList<int>();
    l.addFirst(1);
    l.addFirst(2);
    l.clear();
    expect(l.isEmpty, isTrue);
    expect(l.toList(), isEmpty);
  });

  test('list works correctly after being emptied', () {
    final l = SinglyLinkedList<int>();
    l.addFirst(1);
    l.removeLast();
    l.addFirst(2);
    l.addLast(3);
    expect(l.toList(), [2, 3]);
  });
}