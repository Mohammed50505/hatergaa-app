import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors.dart';
import '../core/theme.dart';
import '../core/utils.dart';
import '../models/app_user.dart';
import '../providers/providers.dart';
import '../widgets/app_text_field.dart';
import '../widgets/misc_widgets.dart';
import '../widgets/primary_button.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key, required this.profile});

  final AppUser profile;

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _governorate;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.profile.name);
    _governorate = TextEditingController(text: widget.profile.governorate);
  }

  @override
  void dispose() {
    _name.dispose();
    _governorate.dispose();
    super.dispose();
  }

  Future<void> _pickGovernorate() async {
    FocusScope.of(context).unfocus();
    final picked = await pickGovernorate(context, current: _governorate.text);
    if (picked != null) setState(() => _governorate.text = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await ref.read(authServiceProvider).updateProfile(
            uid: widget.profile.uid,
            name: _name.text,
            governorate: _governorate.text,
          );
      navigator.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('تم حفظ بياناتك')));
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تعديل بياناتي', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppTextField(
                  label: 'الاسم بالكامل',
                  controller: _name,
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      (v == null || v.trim().length < 3) ? 'اكتب اسمك بالكامل' : null,
                ),
                const SizedBox(height: 18),
                AppTextField(
                  label: 'المحافظة',
                  controller: _governorate,
                  readOnly: true,
                  onTap: _pickGovernorate,
                  suffix: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.textMuted),
                  ),
                  validator: (v) => (v == null || v.isEmpty) ? 'اختار المحافظة' : null,
                ),
                const SizedBox(height: 18),
                const Text(
                  'رقم الموبايل',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSoft,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.segmentBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        AppUtils.formatAccountPhone(widget.profile.phone),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'رقم الموبايل هو اللي بتسجّل بيه الدخول، فمش بيتعدّل.',
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
                const SizedBox(height: 28),
                PrimaryButton(label: 'حفظ', loading: _loading, onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
