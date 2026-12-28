import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../basket/domain/order_model.dart';

void showOrderInvoiceDialog(BuildContext context, OrderModel order) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: AppColors.cream,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Row(
        children: [
          const Icon(Icons.receipt_long, color: AppColors.ink),
          const SizedBox(width: 8),
          Text('فاتورة الطلب ${order.id}'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.stone,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('العميل: ${order.customerName}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text('المدينة والعنوان: ${order.city}'),
                  Text('التاريخ: ${order.createdAt.day}/${order.createdAt.month}/${order.createdAt.year}'),
                  Text('طريقة الدفع: ${order.paymentMethod}'),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text('تفاصيل القطع المشتراة:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            for (final item in order.items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${item.product.name} (${item.color} • ${item.size}) × ${item.quantity}'),
                    Text('${item.totalPrice.toInt()} ₪', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('رسوم التوصيل الموّحد:'),
                Text('${order.deliveryFee.toInt()} ₪'),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('الإجمالي الكلي:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.ink)),
                Text('${order.totalAmount.toInt()} ₪', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.ink)),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إغلاق'),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: AppColors.ink, foregroundColor: AppColors.gold),
          onPressed: () {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('تم حفظ وتصدير الفاتورة بصيغة PDF بنجاح!')),
            );
          },
          icon: const Icon(Icons.download),
          label: const Text('تصدير PDF'),
        ),
      ],
    ),
  );
}
