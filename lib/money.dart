import 'package:intl/intl.dart';

/// All money is kept in whole cents, so there are never floating point errors.
final _withCents = NumberFormat.currency(locale: 'en_US', symbol: '\$', decimalDigits: 2);
final _noCents = NumberFormat.currency(locale: 'en_US', symbol: '\$', decimalDigits: 0);

String money(int cents, {bool showCents = true}) => (showCents ? _withCents : _noCents).format(cents / 100);

/// Spare change to the next whole dollar: $4.60 gives 40 cents, $5.00 gives 0.
int spareChange(int amountCents) {
  final rest = amountCents % 100;
  return rest == 0 ? 0 : 100 - rest;
}

/// What goes into the jar after the user's boost (1x, 2x or 3x).
int roundUp(int amountCents, int multiplier) => spareChange(amountCents) * multiplier;

int nextDollar(int amountCents) => amountCents + spareChange(amountCents);

/// "4.60", "4,6" or "$4.60" becomes 460. Returns null when it isn't a valid amount.
int? parseAmount(String text) {
  final clean = text.replaceAll(RegExp(r'[\$\s]'), '').replaceAll(',', '.');
  if (!RegExp(r'^\d+(\.\d{0,2})?$').hasMatch(clean)) return null;
  final cents = (double.parse(clean) * 100).round();
  return cents > 0 ? cents : null;
}

int percentOf(int part, int whole) => whole <= 0 ? 0 : ((part / whole) * 100).clamp(0, 100).round();
