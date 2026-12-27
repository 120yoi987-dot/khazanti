enum PaymentMethodType {
  cashOnDelivery,
  applePay,
  googlePay,
  palPay,
  jawwalPay,
  reflect,
  creditCard,
  walletBalance,
}

class PaymentOption {
  final PaymentMethodType type;
  final String title;
  final String subtitle;
  final String iconName;

  const PaymentOption({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.iconName,
  });
}

const List<PaymentOption> availablePaymentOptions = [
  PaymentOption(
    type: PaymentMethodType.cashOnDelivery,
    title: 'الدفع نقداً عند الاستلام (COD)',
    subtitle: 'تسديد المبلغ لمندوب التوصيل عند استلام الطلبية',
    iconName: 'money',
  ),
  PaymentOption(
    type: PaymentMethodType.applePay,
    title: 'Apple Pay',
    subtitle: 'دفع سريع وآمن بنقرة واحدة على أجهزة الآيفون',
    iconName: 'apple',
  ),
  PaymentOption(
    type: PaymentMethodType.palPay,
    title: 'محفظة PalPay الإلكترونية',
    subtitle: 'دفع فوري عبر حساب محفظة PalPay',
    iconName: 'account_balance_wallet',
  ),
  PaymentOption(
    type: PaymentMethodType.jawwalPay,
    title: 'محفظة Jawwal Pay',
    subtitle: 'دفع فوري عبر رقم محفظة جوال باي',
    iconName: 'phone_android',
  ),
  PaymentOption(
    type: PaymentMethodType.reflect,
    title: 'تطبيق Reflect',
    subtitle: 'دفع فوري مباشر عبر بنك العربي / Reflect',
    iconName: 'credit_card',
  ),
  PaymentOption(
    type: PaymentMethodType.creditCard,
    title: 'بطاقة فيزا / ماستركارد',
    subtitle: 'دفع آمن مع التشفير البنكي المباشر SSL',
    iconName: 'payment',
  ),
];
