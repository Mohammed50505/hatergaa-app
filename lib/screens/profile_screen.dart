import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme.dart';
import '../core/utils.dart';
import '../providers/providers.dart';
import '../widgets/misc_widgets.dart';
import 'about_screen.dart';
import 'admin_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('تسجيل الخروج',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text('متأكد إنك عايز تسجّل خروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء',
                style: TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'خروج',
              style: TextStyle(
                  color: AppColors.danger, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(authServiceProvider).signOut();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).valueOrNull;
    final user = ref.watch(authStateProvider).valueOrNull;
    final name = profile?.name ?? user?.displayName ?? 'مستخدم';
    final isAdmin = ref.watch(isAdminProvider);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
        children: [
          Center(child: Avatar(letter: AppUtils.initial(name), size: 92)),
          const SizedBox(height: 16),
          Center(
            child: Text(
              name,
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
            ),
          ),
          if (profile != null) ...[
            const SizedBox(height: 6),
            Center(
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  profile.displayPhone,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 14, color: AppColors.textMuted),
                const SizedBox(width: 3),
                Text(
                  profile.governorate,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 28),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: kSoftShadow,
            ),
            child: Column(
              children: [
                if (isAdmin) ...[
                  _Tile(
                    icon: Icons.admin_panel_settings_outlined,
                    label: 'لوحة تحكم الأدمن',
                    color: AppColors.primary,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AdminScreen()),
                    ),
                  ),
                  const Divider(
                      height: 1,
                      color: AppColors.border,
                      indent: 18,
                      endIndent: 18),
                ],
                _Tile(
                  icon: Icons.edit_outlined,
                  label: 'تعديل بياناتي',
                  onTap: () {
                    if (profile == null) {
                      showSnack(
                          context, 'بيانات حسابك لسه بتتحمّل، استنى ثانية');
                      return;
                    }
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => EditProfileScreen(profile: profile)),
                    );
                  },
                ),
                const Divider(
                    height: 1,
                    color: AppColors.border,
                    indent: 18,
                    endIndent: 18),
                _Tile(
                  icon: Icons.info_outline_rounded,
                  label: 'عن التطبيق',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AboutScreen()),
                  ),
                ),
                const Divider(
                    height: 1,
                    color: AppColors.border,
                    indent: 18,
                    endIndent: 18),
                _Tile(
                  icon: Icons.logout_rounded,
                  label: 'تسجيل الخروج',
                  color: AppColors.danger,
                  showChevron: false,
                  onTap: () => _logout(context, ref),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.text,
    this.showChevron = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w800, color: color),
              ),
            ),
            if (showChevron)
              const Icon(Icons.arrow_forward_ios_rounded,
                  size: 14, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
