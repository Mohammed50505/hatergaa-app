import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors.dart';
import '../core/theme.dart';
import '../core/utils.dart';
import '../models/app_user.dart';
import '../models/report.dart';
import '../providers/providers.dart';
import '../widgets/misc_widgets.dart';
import '../widgets/report_widgets.dart';
import 'report_details_screen.dart';

class AdminScreen extends ConsumerWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    if (!ref.watch(isAdminProvider)) {
      return const Scaffold(
        body: Center(child: Text('مفيش صلاحية للدخول هنا')),
      );
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('لوحة تحكم الأدمن',
              style: TextStyle(fontWeight: FontWeight.w800)),
          bottom: const TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textMuted,
            indicatorColor: AppColors.primary,
            labelStyle: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
            tabs: [
              Tab(text: 'إحصائيات'),
              Tab(text: 'البلاغات'),
              Tab(text: 'المستخدمين'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_StatsTab(), _ReportsTab(), _UsersTab()],
        ),
      ),
    );
  }
}


class _StatsTab extends ConsumerWidget {
  const _StatsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports =
        ref.watch(allReportsProvider).valueOrNull ?? const <Report>[];
    final users = ref.watch(allUsersProvider).valueOrNull ?? const <AppUser>[];

    final active = reports.where((r) => !r.isClosed).length;
    final closed = reports.length - active;
    final lost = reports.where((r) => r.type == ReportType.lost).length;
    final found = reports.length - lost;
    final blocked = users.where((u) => u.blocked).length;

    Widget card(String value, String label, IconData icon, Color color) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: kSoftShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 26),
            const Spacer(),
            Text(
              AppUtils.arDigits(value),
              style: TextStyle(
                  fontSize: 28, fontWeight: FontWeight.w800, color: color),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.25,
          children: [
            card('${users.length}', 'عدد المستخدمين', Icons.people_alt_outlined,
                AppColors.primary),
            card('${reports.length}', 'إجمالي البلاغات',
                Icons.description_outlined, AppColors.text),
            card('$active', 'بلاغات نشطة', Icons.pending_actions_outlined,
                AppColors.primary),
            card('$closed', 'بلاغات اتقفلت', Icons.check_circle_outline,
                AppColors.greyChipText),
            card('$lost', 'بلاغات مفقودات', Icons.search_off_rounded,
                AppColors.lost),
            card('$found', 'بلاغات موجودات', Icons.inventory_2_outlined,
                AppColors.found),
          ],
        ),
        const SizedBox(height: 12),
        if (blocked > 0)
          Text(
            'عدد المستخدمين المحظورين: ${AppUtils.arDigits(blocked)}',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
        const SizedBox(height: 4),
        const Text(
          'الإحصائيات محسوبة على آخر 200 بلاغ.',
          style: TextStyle(fontSize: 11, color: AppColors.textMuted),
        ),
      ],
    );
  }
}


class _ReportsTab extends ConsumerWidget {
  const _ReportsTab();

  Future<void> _delete(BuildContext context, WidgetRef ref, Report r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('حذف البلاغ',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content:
            Text('هتحذف بلاغ "${r.title}" نهائيًا. مينفعش تتراجع بعد كده.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء',
                style: TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'احذف',
              style: TextStyle(
                  color: AppColors.danger, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(reportServiceProvider).delete(r.id);
      if (context.mounted) showSnack(context, 'تم حذف البلاغ');
    } catch (e) {
      if (context.mounted) showSnack(context, friendlyError(e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(allReportsProvider);
    return async.when(
      loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary)),
      error: (e, _) => EmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'مقدرناش نحمّل البلاغات',
        subtitle: friendlyError(e),
      ),
      data: (reports) {
        if (reports.isEmpty) {
          return const EmptyState(
              icon: Icons.inbox_outlined, title: 'مفيش بلاغات');
        }
        return ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: reports.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final r = reports[i];
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: kSoftShadow,
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.fromLTRB(8, 6, 14, 6),
                onTap: () => openReport(context, r),
                leading: IconButton(
                  tooltip: 'حذف',
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: AppColors.danger),
                  onPressed: () => _delete(context, ref, r),
                ),
                title: Text(
                  r.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 14),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${r.ownerName} · ${AppUtils.timeAgo(r.createdAt)}'
                    '${r.isClosed ? ' · مقفول' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textMuted),
                  ),
                ),
                trailing: StatusChip.type(r.type),
              ),
            );
          },
        );
      },
    );
  }
}



class _UsersTab extends ConsumerWidget {
  const _UsersTab();

  Future<void> _toggleBlock(
      BuildContext context, WidgetRef ref, AppUser u) async {
    final block = !u.blocked;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(block ? 'حظر المستخدم' : 'إلغاء الحظر',
            style: const TextStyle(fontWeight: FontWeight.w800)),
        content: Text(block
            ? '${u.name} مش هيقدر يستخدم التطبيق ولا ينشر بلاغات.'
            : 'هيرجع ${u.name} يستخدم التطبيق عادي.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء',
                style: TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              block ? 'احظر' : 'ألغِ الحظر',
              style: TextStyle(
                color: block ? AppColors.danger : AppColors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(authServiceProvider).setBlocked(u.uid, block);
      if (context.mounted)
        showSnack(context, block ? 'تم حظر المستخدم' : 'تم إلغاء الحظر');
    } catch (e) {
      if (context.mounted) showSnack(context, friendlyError(e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(authStateProvider).valueOrNull?.uid;
    final async = ref.watch(allUsersProvider);
    return async.when(
      loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary)),
      error: (e, _) => EmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'مقدرناش نحمّل المستخدمين',
        subtitle: friendlyError(e),
      ),
      data: (users) {
        if (users.isEmpty) {
          return const EmptyState(
              icon: Icons.people_outline, title: 'مفيش مستخدمين');
        }
        return ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: users.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final u = users[i];
            final canBlock = !u.isAdmin && u.uid != me;
            return Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: kSoftShadow,
              ),
              child: Row(
                children: [
                  Avatar(letter: u.initial, size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                u.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800, fontSize: 14),
                              ),
                            ),
                            if (u.isAdmin) ...[
                              const SizedBox(width: 6),
                              const StatusChip(
                                label: 'أدمن',
                                bg: AppColors.foundBg,
                                fg: AppColors.found,
                              ),
                            ],
                            if (u.blocked) ...[
                              const SizedBox(width: 6),
                              const StatusChip(
                                label: 'محظور',
                                bg: AppColors.lostBg,
                                fg: AppColors.danger,
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 3),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              '${AppUtils.formatAccountPhone(u.phone)}  ·  ${u.governorate}',
                              style: const TextStyle(
                                  fontSize: 11, color: AppColors.textMuted),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (canBlock)
                    TextButton(
                      onPressed: () => _toggleBlock(context, ref, u),
                      child: Text(
                        u.blocked ? 'ألغِ الحظر' : 'حظر',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color:
                              u.blocked ? AppColors.primary : AppColors.danger,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
