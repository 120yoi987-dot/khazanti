class WalletModel {
  final double balanceNis;
  final int loyaltyPoints;
  final List<WalletTransaction> transactions;

  const WalletModel({
    required this.balanceNis,
    required this.loyaltyPoints,
    required this.transactions,
  });

  WalletModel copyWith({
    double? balanceNis,
    int? loyaltyPoints,
    List<WalletTransaction>? transactions,
  }) {
    return WalletModel(
      balanceNis: balanceNis ?? this.balanceNis,
      loyaltyPoints: loyaltyPoints ?? this.loyaltyPoints,
      transactions: transactions ?? this.transactions,
    );
  }
}

class WalletTransaction {
  final String id;
  final String title;
  final double amount;
  final bool isCredit;
  final DateTime date;

  const WalletTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.isCredit,
    required this.date,
  });
}
