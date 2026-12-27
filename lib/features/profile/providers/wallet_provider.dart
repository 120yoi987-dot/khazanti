import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/wallet_model.dart';

class WalletNotifier extends StateNotifier<WalletModel> {
  WalletNotifier()
      : super(
          WalletModel(
            balanceNis: 35.0,
            loyaltyPoints: 120,
            transactions: [
              WalletTransaction(
                id: 'tx_1',
                title: 'مكافأة الانضمام لخِزانتي',
                amount: 20.0,
                isCredit: true,
                date: DateTime.now().subtract(const Duration(days: 7)),
              ),
              WalletTransaction(
                id: 'tx_2',
                title: 'نقاط مكافأة تقييم متجر نَسج',
                amount: 15.0,
                isCredit: true,
                date: DateTime.now().subtract(const Duration(days: 2)),
              ),
            ],
          ),
        );

  void redeemPoints(int points) {
    if (state.loyaltyPoints >= points) {
      final nisValue = points / 10.0;
      final newTx = WalletTransaction(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        title: 'استبدال $points نقطة ولاء',
        amount: nisValue,
        isCredit: true,
        date: DateTime.now(),
      );
      state = state.copyWith(
        balanceNis: state.balanceNis + nisValue,
        loyaltyPoints: state.loyaltyPoints - points,
        transactions: [newTx, ...state.transactions],
      );
    }
  }

  void useBalance(double amount) {
    if (state.balanceNis >= amount) {
      final newTx = WalletTransaction(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        title: 'خصم من الرصيد للشراء',
        amount: amount,
        isCredit: false,
        date: DateTime.now(),
      );
      state = state.copyWith(
        balanceNis: state.balanceNis - amount,
        transactions: [newTx, ...state.transactions],
      );
    }
  }

  void addPointsFromPurchase(double amountSpent) {
    final earnedPoints = (amountSpent / 10).round();
    state = state.copyWith(
      loyaltyPoints: state.loyaltyPoints + earnedPoints,
    );
  }
}

final walletProvider = StateNotifierProvider<WalletNotifier, WalletModel>((ref) {
  return WalletNotifier();
});
