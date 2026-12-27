import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/garment_painter.dart';
import '../../market/providers/market_providers.dart';

class CompareProductsScreen extends ConsumerStatefulWidget {
  const CompareProductsScreen({super.key});

  @override
  ConsumerState<CompareProductsScreen> createState() => _CompareProductsScreenState();
}

class _CompareProductsScreenState extends ConsumerState<CompareProductsScreen> {
  int item1 = 0;
  int item2 = 1;

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('مقارنة المنتجات'),
      ),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.ink)),
        error: (err, _) => Center(child: Text('حدث خطأ: $err')),
        data: (products) {
          if (products.length < 2) {
            return const Center(child: Text('يلزم وجود منتجين على الأقل للمقارنة'));
          }

          final p1 = products[item1 < products.length ? item1 : 0];
          final p2 = products[item2 < products.length ? item2 : 1];

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: item1 < products.length ? item1 : 0,
                        decoration: const InputDecoration(labelText: 'القطعة الأولى'),
                        items: [
                          for (int i = 0; i < products.length; i++)
                            DropdownMenuItem(value: i, child: Text(products[i].name)),
                        ],
                        onChanged: (v) => setState(() => item1 = v!),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: item2 < products.length ? item2 : 1,
                        decoration: const InputDecoration(labelText: 'القطعة الثانية'),
                        items: [
                          for (int i = 0; i < products.length; i++)
                            DropdownMenuItem(value: i, child: Text(products[i].name)),
                        ],
                        onChanged: (v) => setState(() => item2 = v!),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: Card(
                    color: AppColors.stone,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Table(
                        border: TableBorder.all(color: Colors.black12, width: 1),
                        columnWidths: const {
                          0: FlexColumnWidth(1),
                          1: FlexColumnWidth(1.5),
                          2: FlexColumnWidth(1.5),
                        },
                        children: [
                          TableRow(
                            children: [
                              const _TableCellHeader('المعيار'),
                              _TableCellHeader(p1.name),
                              _TableCellHeader(p2.name),
                            ],
                          ),
                          TableRow(
                            children: [
                              const _TableCellLabel('الرسم/الشكل'),
                              Center(
                                child: SizedBox(
                                  width: 60,
                                  height: 60,
                                  child: CustomPaint(
                                    painter: GarmentPainter(pants: p1.pants, color: AppColors.shades[p1.color] ?? AppColors.accentBlue),
                                  ),
                                ),
                              ),
                              Center(
                                child: SizedBox(
                                  width: 60,
                                  height: 60,
                                  child: CustomPaint(
                                    painter: GarmentPainter(pants: p2.pants, color: AppColors.shades[p2.color] ?? AppColors.accentBlue),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          TableRow(
                            children: [
                              const _TableCellLabel('المتجر / المحل'),
                              _TableCellValue(p1.shop),
                              _TableCellValue(p2.shop),
                            ],
                          ),
                          TableRow(
                            children: [
                              const _TableCellLabel('السعر'),
                              _TableCellValue('${p1.price.toInt()} ₪'),
                              _TableCellValue('${p2.price.toInt()} ₪'),
                            ],
                          ),
                          TableRow(
                            children: [
                              const _TableCellLabel('اللون الرئيسي'),
                              _TableCellValue(p1.color),
                              _TableCellValue(p2.color),
                            ],
                          ),
                          TableRow(
                            children: [
                              const _TableCellLabel('النوع'),
                              _TableCellValue(p1.pants ? 'بنطلون' : 'قميص'),
                              _TableCellValue(p2.pants ? 'بنطلون' : 'قميص'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: AppColors.ink, foregroundColor: AppColors.gold),
                        onPressed: () => context.push('/product/${p1.id}'),
                        child: Text('عرض ${p1.name}'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(backgroundColor: AppColors.ink, foregroundColor: AppColors.gold),
                        onPressed: () => context.push('/product/${p2.id}'),
                        child: Text('عرض ${p2.name}'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TableCellHeader extends StatelessWidget {
  final String text;
  const _TableCellHeader(this.text);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(text, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.ink)),
    );
  }
}

class _TableCellLabel extends StatelessWidget {
  final String text;
  const _TableCellLabel(this.text);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
    );
  }
}

class _TableCellValue extends StatelessWidget {
  final String text;
  const _TableCellValue(this.text);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Text(text, textAlign: TextAlign.center),
    );
  }
}
