import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/auth_provider.dart';

class MerchantAuthScreen extends ConsumerStatefulWidget {
  const MerchantAuthScreen({super.key});

  @override
  ConsumerState<MerchantAuthScreen> createState() => _MerchantAuthScreenState();
}

class _MerchantAuthScreenState extends ConsumerState<MerchantAuthScreen> {
  int _step = 0;
  final _storeNameController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cityController = TextEditingController(text: 'رام الله - شارع الإرسال');
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _storeNameController.dispose();
    _ownerNameController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('تسجيل حساب تاجر جديد'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      _stepCircle(1, _step >= 0),
                      Expanded(child: Container(height: 2, color: _step >= 1 ? AppColors.ink : Colors.grey.shade300)),
                      _stepCircle(2, _step >= 1),
                      Expanded(child: Container(height: 2, color: _step >= 2 ? AppColors.ink : Colors.grey.shade300)),
                      _stepCircle(3, _step >= 2),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (_step == 0) ...[
                    const Text('معلومات المتجر', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _storeNameController,
                      decoration: const InputDecoration(
                        hintText: 'اسم المحل / العلامة التجارية',
                        prefixIcon: Icon(Icons.store),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty ? 'يرجى إدخال اسم المحل' : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _ownerNameController,
                      decoration: const InputDecoration(
                        hintText: 'اسم صاحب المحل',
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty ? 'يرجى إدخال اسم صاحب المحل' : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        hintText: 'رقم الهاتف للتواصل',
                        prefixIcon: Icon(Icons.phone),
                      ),
                      validator: (v) => v == null || v.trim().length < 9 ? 'يرجى إدخال رقم هاتف صحيح' : null,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.ink,
                        foregroundColor: AppColors.gold,
                        minimumSize: const Size.fromHeight(50),
                      ),
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          setState(() => _step = 1);
                        }
                      },
                      child: const Text('المتابعة للخطوة التالية'),
                    ),
                  ] else if (_step == 1) ...[
                    const Text('موقع المتجر والتوثيق', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _cityController,
                      decoration: const InputDecoration(
                        hintText: 'المدينة والمنطقة (مثال: رام الله - شارع الإرسال)',
                        prefixIcon: Icon(Icons.location_on),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty ? 'يرجى إدخال الموقع' : null,
                    ),
                    const SizedBox(height: 14),
                    Card(
                      color: AppColors.stone,
                      elevation: 0,
                      child: ListTile(
                        leading: const Icon(Icons.cloud_upload_outlined, color: AppColors.ink),
                        title: const Text('رفع شعار وغلاف المحل'),
                        subtitle: const Text('PNG / JPG (تم التحديد بنجاح)'),
                        onTap: () {},
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => setState(() => _step = 0),
                            child: const Text('السابق'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.ink,
                              foregroundColor: AppColors.gold,
                              minimumSize: const Size.fromHeight(50),
                            ),
                            onPressed: isLoading
                                ? null
                                : () async {
                                    if (_formKey.currentState!.validate()) {
                                      final success = await ref
                                          .read(authControllerProvider.notifier)
                                          .registerMerchant(
                                            storeName: _storeNameController.text.trim(),
                                            ownerName: _ownerNameController.text.trim(),
                                            phone: _phoneController.text.trim(),
                                            city: _cityController.text.trim(),
                                          );
                                      if (success && mounted) {
                                        setState(() => _step = 2);
                                      }
                                    }
                                  },
                            child: isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(color: AppColors.gold, strokeWidth: 2),
                                  )
                                : const Text('إرسال الطلب'),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    const Icon(Icons.check_circle_outline, size: 80, color: Colors.green),
                    const SizedBox(height: 16),
                    const Text(
                      'تم إرسال طلب الانضمام بنجاح!',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.ink),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'فريق خِزانتي يدقق طلبك حالياً، وسيتواصل معك لتفعيل حساب المحل خلال 24 ساعة.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black87),
                    ),
                    const SizedBox(height: 32),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.ink,
                        foregroundColor: AppColors.gold,
                        minimumSize: const Size.fromHeight(50),
                      ),
                      onPressed: () => context.go('/merchant-dashboard'),
                      child: const Text('معاينة لوحة تحكم التاجر التجريبية'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _stepCircle(int number, bool active) {
    return CircleAvatar(
      radius: 16,
      backgroundColor: active ? AppColors.ink : Colors.grey.shade300,
      child: Text(
        '$number',
        style: TextStyle(
          color: active ? AppColors.gold : Colors.grey.shade600,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
