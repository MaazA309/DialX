import 'package:flutter_test/flutter_test.dart';
import 'package:dialx/dsa/stack.dart';

void main() {
  test('last pushed is first popped (LIFO)', () {
    final s = DsaStack<int>();
    s.push(1);
    s.push(2);
    s.push(3);
    expect(s.pop(), 3);
    expect(s.pop(), 2);
    expect(s.pop(), 1);
  });

  test('peek shows the top without removing it', () {
    final s = DsaStack<String>();
    s.push('a');
    s.push('b');
    expect(s.peek(), 'b');
    expect(s.length, 2);
  });

  test('pop and peek on an empty stack return null', () {
    final s = DsaStack<int>();
    expect(s.pop(), isNull);
    expect(s.peek(), isNull);
    expect(s.isEmpty, isTrue);
  });

  test('clear empties the stack', () {
    final s = DsaStack<int>();
    s.push(1);
    s.push(2);
    s.clear();
    expect(s.isEmpty, isTrue);
    expect(s.length, 0);
  });
}