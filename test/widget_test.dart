import 'package:flutter_test/flutter_test.dart';
import 'package:kolomi/money.dart';

void main() {
  test('round-ups go to the next dollar', () {
    expect(spareChange(460), 40); // $4.60 -> 40 cents
    expect(spareChange(1850), 50); // $18.50 -> 50 cents
    expect(spareChange(500), 0); // already a whole dollar
    expect(roundUp(460, 2), 80); // 2x boost
    expect(nextDollar(460), 500);
  });

  test('amounts are read from text', () {
    expect(parseAmount('4.60'), 460);
    expect(parseAmount('\$4,6'), 460);
    expect(parseAmount('abc'), null);
    expect(parseAmount('0'), null);
  });

  test('money is shown in dollars', () {
    expect(money(460), '\$4.60');
    expect(money(120000, showCents: false), '\$1,200');
  });
}
