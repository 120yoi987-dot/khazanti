import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../providers/auth_provider.dart';

class CustomerAuthScreen extends ConsumerStatefulWidget {
  const CustomerAuthScreen({super.key});

  @override
  ConsumerState<CustomerAuthScreen> createState() => _CustomerAuthScreenState();
}

class _CustomerAuthScreenState extends ConsumerState<CustomerAuthScreen> {
  bool _codeSent = false;
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(_codeSent ? 'رمز التأكيد OTP' : 'تسجيل الدخول'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                Icon(
                  _codeSent ? Icons.mark_email_read_outlined : Icons.phone_android,
                  size: 70,
                  color: AppColors.ink,
                ),
                const SizedBox(height: 20),
                Text(
                  _codeSent
                      ? 'أدخل الرمز المرسل إلى هاتفكم'
                      : 'أدخل رقم الهاتف للبدء',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.ink,
                      ),
                ),
                const SizedBox(height: 10),
                Text(
                  _codeSent
                      ? 'تم إرسال رمز مكون من 4 أرقام عبر SMS'
                      : 'سيتم إرسال كود تفعيل لتأكيد رقم هاتفكم.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 32),
                if (!_codeSent) ...[
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      hintText: '059X XXX XXX',
                      prefixIcon: Icon(Icons.phone),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'يرجى إدخال رقم الهاتف';
                      }
                      if (val.trim().length < 9) {
                        return 'رقم الهاتف قصير جداً';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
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
                                  .sendOtp(_phoneController.text.trim());
                              if (success && mounted) {
                                setState(() => _codeSent = true);
                              }
                            }
                          },
                    child: isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(color: AppColors.gold, strokeWidth: 2),
                          )
                        : const Text('إرسال رمز التفعيل'),
                  ),
                ] else ...[
                  TextFormField(
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 4,
                    style: const TextStyle(
                      fontSize: 24,
                      letterSpacing: 8,
                      fontWeight: FontWeight.bold,
                    ),
                    decoration: const InputDecoration(
                      hintText: '• • • •',
                      counterText: '',
                    ),
                    validator: (val) {
                      if (val == null || val.trim().length != 4) {
                        return 'أدخل 4 أرقام';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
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
                                  .verifyOtp(
                                    _phoneController.text.trim(),
                                    _otpController.text.trim(),
                                  );
                              if (mounted && success) {
                                context.go('/shop');
                              }
                            }
                          },
                    child: isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(color: AppColors.gold, strokeWidth: 2),
                          )
                        : const Text('تأكيد والدخول'),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _codeSent = false),
                    child: const Text('تغيير رقم الهاتف'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
