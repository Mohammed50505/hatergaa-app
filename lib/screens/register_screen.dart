import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors.dart';
import '../core/theme.dart';
import '../core/utils.dart';
import '../providers/providers.dart';
import '../widgets/app_text_field.dart';
import '../widgets/misc_widgets.dart';
import '../widgets/primary_button.dart';
import 'login_screen.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _governorate = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _governorate.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _pickGovernorate() async {
    FocusScope.of(context).unfocus();
    final picked = await pickGovernorate(context, current: _governorate.text);
    if (picked != null) setState(() => _governorate.text = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      await ref.read(authServiceProvider).register(
            name: _name.text,
            phone: _phone.text,
            governorate: _governorate.text,
            password: _password.text,
          );
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'إنشاء حساب',
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'خطوة واحدة وتبدأ على طول',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 24),
                      AppTextField(
                        label: 'الاسم بالكامل',
                        controller: _name,
                        hint: 'مثال: محمد الشاذلي',
                        textInputAction: TextInputAction.next,
                        validator: (v) =>
                            (v == null || v.trim().length < 3) ? 'اكتب اسمك بالكامل' : null,
                      ),
                      const SizedBox(height: 16),
                      PhoneField(
                        controller: _phone,
                        textInputAction: TextInputAction.next,
                        validator: (v) => AppUtils.normalizeEgyptPhone(v ?? '') == null
                            ? 'اكتب رقم موبايل مصري صحيح'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: 'المحافظة',
                        controller: _governorate,
                        hint: 'اختار المحافظة',
                        readOnly: true,
                        onTap: _pickGovernorate,
                        suffix: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Icon(Icons.keyboard_arrow_down_rounded,
                              color: AppColors.textMuted),
                        ),
                        validator: (v) =>
                            (v == null || v.isEmpty) ? 'اختار المحافظة' : null,
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: 'كلمة السر',
                        controller: _password,
                        obscureText: _obscure,
                        textInputAction: TextInputAction.next,
                        validator: (v) => (v == null || v.length < 6)
                            ? 'كلمة السر لازم تكون 6 حروف أو أرقام على الأقل'
                            : null,
                        suffix: IconButton(
                          icon: Icon(
                            _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                            size: 20,
                            color: AppColors.textMuted,
                          ),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                      const SizedBox(height: 16),
                      AppTextField(
                        label: 'تأكيد كلمة السر',
                        controller: _confirm,
                        obscureText: _obscure,
                        textInputAction: TextInputAction.done,
                        validator: (v) =>
                            v != _password.text ? 'كلمتين السر مش متطابقين' : null,
                      ),
                      const SizedBox(height: 24),
                      PrimaryButton(
                        label: 'إنشاء الحساب',
                        loading: _loading,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 20, top: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'عندك حساب بالفعل؟ ',
                    style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    ),
                    child: const Text(
                      'سجّل دخولك',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
