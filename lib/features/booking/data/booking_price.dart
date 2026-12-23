// Money of a booking in whole cents, so there are no double rounding errors.
class BookingPrice {
  const BookingPrice({
    required this.unitPrice,
    required this.priceUnit,
    required this.quantity,
    required this.subtotal,
    required this.discount,
    required this.fees,
    required this.total,
  });

  final int unitPrice;
  final String priceUnit; // DAY, NIGHT or MONTH
  final int quantity;
  final int subtotal;
  final int discount;
  final int fees;
  final int total;
}

// The API sends money with at most 2 decimals
int toCents(num value) => (value * 100).round();

// Preview only, the same formulas as "Price" in the API contract
BookingPrice previewPrice({
  required double price,
  required String priceUnit,
  required int quantity,
  required String discountType,
  required double discountValue,
  required String feeType,
  required double feeValue,
}) {
  final unitPrice = toCents(price);
  final subtotal = unitPrice * quantity;
  var discount = _amount(discountType, discountValue, subtotal);
  if (discount > subtotal) discount = subtotal;
  final fees = _amount(feeType, feeValue, subtotal - discount);
  return BookingPrice(
    unitPrice: unitPrice,
    priceUnit: priceUnit,
    quantity: quantity,
    subtotal: subtotal,
    discount: discount,
    fees: fees,
    total: subtotal - discount + fees,
  );
}

// PERCENT of the base rounded half up, or a fixed AMOUNT once per booking
int _amount(String type, double value, int base) {
  return switch (type) {
    // value in hundredths of a percent, so 10000 = the whole base
    'PERCENT' => (base * toCents(value) + 5000) ~/ 10000,
    'AMOUNT' => toCents(value),
    _ => 0,
  };
}
