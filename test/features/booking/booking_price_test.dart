import 'package:flutter_test/flutter_test.dart';
import 'package:julnow_mobile/features/booking/data/booking_price.dart';

BookingPrice price({
  double price = 50,
  int quantity = 2,
  String discountType = 'NONE',
  double discountValue = 0,
  String feeType = 'NONE',
  double feeValue = 0,
  String priceUnit = 'NIGHT',
}) {
  return previewPrice(
    price: price,
    priceUnit: priceUnit,
    quantity: quantity,
    discountType: discountType,
    discountValue: discountValue,
    feeType: feeType,
    feeValue: feeValue,
  );
}

void main() {
  test('the example of the contract', () {
    final result = price(
      discountType: 'PERCENT',
      discountValue: 10,
      feeType: 'PERCENT',
      feeValue: 5,
    );

    expect(result.subtotal, 10000);
    expect(result.discount, 1000);
    expect(result.fees, 450);
    expect(result.total, 9450);
  });

  test('AMOUNT discount and fee count once per booking', () {
    final result = price(
      quantity: 3,
      discountType: 'AMOUNT',
      discountValue: 7.5,
      feeType: 'AMOUNT',
      feeValue: 2.25,
    );

    expect(result.subtotal, 15000);
    expect(result.discount, 750);
    expect(result.fees, 225);
    expect(result.total, 14475);
  });

  test('a discount is never more than the subtotal', () {
    final result = price(
      discountType: 'AMOUNT',
      discountValue: 500,
      feeType: 'PERCENT',
      feeValue: 10,
    );

    expect(result.discount, 10000);
    expect(result.fees, 0);
    expect(result.total, 0);
  });

  test('half a cent rounds up, as doubles would not', () {
    // 10% of 1.05 is 0.105, then 50% of 0.95 is 0.475
    final result = price(
      price: 1.05,
      quantity: 1,
      discountType: 'PERCENT',
      discountValue: 10,
      feeType: 'PERCENT',
      feeValue: 50,
    );

    expect(result.discount, 11);
    expect(result.fees, 47);
    expect(result.total, 141);
  });

  test('a percent with decimals', () {
    final result = price(
      price: 333.33,
      quantity: 3,
      feeType: 'PERCENT',
      feeValue: 2.5,
    );

    // 2.5% of 999.99 is 24.99975
    expect(result.subtotal, 99999);
    expect(result.fees, 2500);
    expect(result.total, 102499);
  });

  test('months multiply the monthly price', () {
    final result = price(price: 250, quantity: 12, priceUnit: 'MONTH');

    expect(result.subtotal, 300000);
    expect(result.total, 300000);
  });
}
