// A saved test card. The server keeps only the brand and the last 4 digits.
class PaymentCard {
  const PaymentCard({
    required this.id,
    required this.brand,
    required this.last4,
    required this.isDefault,
  });

  final int id;
  final String brand;
  final String last4;
  final bool isDefault;

  String get label => '$brand •••• $last4';

  factory PaymentCard.fromJson(Map<String, dynamic> json) {
    return PaymentCard(
      id: json['id'] as int,
      brand: json['brand'] as String,
      last4: json['last4'] as String,
      isDefault: json['isDefault'] as bool,
    );
  }
}
