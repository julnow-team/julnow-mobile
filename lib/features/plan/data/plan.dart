// An item of GET /api/subscriptions/plans
class Plan {
  const Plan({
    required this.code,
    required this.name,
    required this.priceMonthly,
    required this.listingLimit,
    required this.trialDays,
  });

  final String code;
  final String name;
  final double priceMonthly;
  final int listingLimit;
  final int trialDays;

  factory Plan.fromJson(Map<String, dynamic> json) {
    return Plan(
      code: json['code'] as String,
      name: json['name'] as String,
      priceMonthly: (json['priceMonthly'] as num).toDouble(),
      listingLimit: json['listingLimit'] as int,
      trialDays: json['trialDays'] as int,
    );
  }
}

// GET /api/subscriptions/me
class Subscription {
  const Subscription({
    required this.planCode,
    required this.status,
    required this.endsAt,
    required this.listingLimit,
  });

  final String planCode;
  final String status;
  final DateTime endsAt;
  final int listingLimit; // 0 = no running plan

  bool get running => listingLimit > 0;

  bool get trialRunning => status == 'TRIALING' && running;

  // A running paid plan can't be changed
  bool get canChoosePlan => !(status == 'ACTIVE' && running);

  // A part of a day counts as a day
  int daysLeft(DateTime now) {
    final hours = endsAt.difference(now).inMinutes / 60;
    return hours <= 0 ? 0 : (hours / 24).ceil();
  }

  factory Subscription.fromJson(Map<String, dynamic> json) {
    return Subscription(
      planCode: json['planCode'] as String,
      status: json['status'] as String,
      endsAt: DateTime.parse(json['endsAt'] as String),
      listingLimit: json['listingLimit'] as int,
    );
  }
}

// Made by checkout, charged by pay
class Invoice {
  const Invoice({
    required this.id,
    required this.planCode,
    required this.amount,
    required this.status,
    required this.periodStart,
    required this.periodEnd,
  });

  final int id;
  final String planCode;
  final double amount;
  final String status;
  final DateTime periodStart;
  final DateTime periodEnd;

  factory Invoice.fromJson(Map<String, dynamic> json) {
    return Invoice(
      id: json['id'] as int,
      planCode: json['planCode'] as String,
      amount: (json['amount'] as num).toDouble(),
      status: json['status'] as String,
      periodStart: DateTime.parse(json['periodStart'] as String),
      periodEnd: DateTime.parse(json['periodEnd'] as String),
    );
  }
}

// The same in both languages
String planName(String code) {
  return switch (code) {
    'TRIAL' => 'Trial',
    'STARTER' => 'Starter',
    'PRO' => 'Pro',
    _ => code,
  };
}
