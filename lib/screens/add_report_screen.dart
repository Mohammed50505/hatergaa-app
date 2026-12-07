import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../core/errors.dart';
import '../core/theme.dart';
import '../core/utils.dart';
import '../models/app_user.dart';
import '../models/report.dart';
import '../providers/providers.dart';
import '../widgets/app_text_field.dart';
import '../widgets/misc_widgets.dart';
import '../widgets/primary_button.dart';

class AddReportScreen extends ConsumerStatefulWidget {
  const AddReportScreen({super.key});

  @override
  ConsumerState<AddReportScreen> createState() => _AddReportScreenState();
}

class _AddReportScreenState extends ConsumerState<AddReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _area = TextEditingController();
  final _description = TextEditingController();
  final _phone = TextEditingController();

  ReportType _type = ReportType.lost;
  ReportCategory _category = ReportCategory.wallet;
  Uint8List? _imageBytes;
  bool _agreed = false;
  bool _loading = false;

 
  static const _maxImageBytes = 600 * 1024;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileProvider).valueOrNull;
    if (profile != null && profile.phone.isNotEmpty) {
      _phone.text = profile.localPhone;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _area.dispose();
    _description.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined, color: AppColors.primary),
              title: const Text('الكاميرا', style: TextStyle(fontWeight: FontWeight.w700)),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: AppColors.primary),
              title: const Text('المعرض', style: TextStyle(fontWeight: FontWeight.w700)),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (source == null) return;

    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 55,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      if (bytes.length > _maxImageBytes) {
        showSnack(context, 'الصورة كبيرة، اختار صورة تانية');
        return;
      }
      setState(() => _imageBytes = bytes);
    } catch (_) {
      if (mounted) showSnack(context, 'مقدرناش نفتح الصورة، حاول تاني');
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreed) {
      showSnack(context, 'لازم توافق إن رقم التواصل يظهر مع البلاغ');
      return;
    }
    final user = ref.read(authStateProvider).valueOrNull;
    if (user == null) return;

    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      final profile = ref.read(profileProvider).valueOrNull;
      final owner = profile ??
          AppUser(
            uid: user.uid,
            name: user.displayName ?? 'مستخدم',
            phone: '',
            governorate: '',
            createdAt: DateTime.now(),
          );
      final ten = AppUtils.normalizeEgyptPhone(_phone.text)!;

      await ref.read(reportServiceProvider).create(
            type: _type,
            title: _title.text,
            category: _category,
            area: _area.text,
            description: _description.text,
            contactPhone: '0$ten',
            owner: owner,
            imageBase64: _imageBytes == null ? null : base64Encode(_imageBytes!),
          );

      navigator.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('تم نشر البلاغ بنجاح ')));
    } catch (e) {
      if (mounted) showSnack(context, friendlyError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'بلاغ جديد',
                        style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const BackSquare(),
                  ],
                ),
                const SizedBox(height: 18),

                // نوع البلاغ
                Row(
                  children: [
                    _TypeButton(
                      label: 'فقدت حاجة',
                      selected: _type == ReportType.lost,
                      onTap: () => setState(() => _type = ReportType.lost),
                    ),
                    const SizedBox(width: 10),
                    _TypeButton(
                      label: 'لقيت حاجة',
                      selected: _type == ReportType.found,
                      onTap: () => setState(() => _type = ReportType.found),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // الصورة
                _buildImagePicker(),
                const SizedBox(height: 18),

                AppTextField(
                  label: 'عنوان البلاغ',
                  controller: _title,
                  hint: 'مثال: محفظة جلد بني',
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      (v == null || v.trim().length < 3) ? 'اكتب عنوان للبلاغ' : null,
                ),
                const SizedBox(height: 18),

                const Text(
                  'الفئة',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSoft,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in ReportCategory.values)
                      GestureDetector(
                        onTap: () => setState(() => _category = c),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                          decoration: BoxDecoration(
                            color: _category == c ? AppColors.primary : Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: _category == c ? AppColors.primary : AppColors.border,
                            ),
                          ),
                          child: Text(
                            c.label,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: _category == c ? Colors.white : AppColors.text,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 18),

                AppTextField(
                  label: 'المنطقة',
                  controller: _area,
                  hint: 'مثال: المعادي، القاهرة',
                  textInputAction: TextInputAction.next,
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'اكتب المنطقة' : null,
                ),
                const SizedBox(height: 18),

                AppTextField(
                  label: 'الوصف',
                  controller: _description,
                  hint: 'اكتب وصف بسيط للحاجة...',
                  maxLines: 4,
                  keyboardType: TextInputType.multiline,
                  validator: (v) =>
                      (v == null || v.trim().length < 5) ? 'اكتب وصف بسيط للحاجة' : null,
                ),
                const SizedBox(height: 18),

                PhoneField(
                  label: 'رقم التواصل اللي هيظهر مع البلاغ',
                  hint: '01X XXXX XXXX',
                  controller: _phone,
                  showCountryCode: false,
                  textInputAction: TextInputAction.done,
                  validator: (v) => AppUtils.normalizeEgyptPhone(v ?? '') == null
                      ? 'اكتب رقم موبايل مصري صحيح'
                      : null,
                ),
                const SizedBox(height: 14),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Checkbox(
                        value: _agreed,
                        activeColor: AppColors.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        onChanged: (v) => setState(() => _agreed = v ?? false),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'موافق إن رقم التواصل يظهر مع البلاغ عشان الناس تقدر تتصل بيا.',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.7,
                          color: AppColors.textSoft,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                PrimaryButton(
                  label: 'انشر البلاغ',
                  loading: _loading,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    if (_imageBytes != null) {
      return Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.memory(
              _imageBytes!,
              width: double.infinity,
              height: 170,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: 8,
            left: 8,
            child: GestureDetector(
              onTap: () => setState(() => _imageBytes = null),
              child: Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.close_rounded, size: 18),
              ),
            ),
          ),
        ],
      );
    }
    return GestureDetector(
      onTap: _pickImage,
      child: CustomPaint(
        painter: const DashedRRectPainter(color: Color(0xFFC9C3B2)),
        child: Container(
          height: 56,
          alignment: Alignment.center,
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.photo_camera_outlined, size: 20, color: AppColors.textSoft),
              SizedBox(width: 8),
              Text(
                'ضيف صورة (اختياري)',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeButton extends StatelessWidget {
  const _TypeButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: selected ? AppColors.primary : AppColors.border),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: selected ? Colors.white : AppColors.text,
            ),
          ),
        ),
      ),
    );
  }
}
