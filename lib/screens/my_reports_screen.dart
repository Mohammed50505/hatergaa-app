import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors.dart';
import '../core/theme.dart';
import '../core/utils.dart';
import '../models/report.dart';
import '../providers/providers.dart';
import '../widgets/report_widgets.dart';
import 'report_details_screen.dart';

class MyReportsScreen extends ConsumerWidget {
  const MyReportsScreen({super.key});

  Future<void> _confirmClose(BuildContext context, WidgetRef ref, Report r) async {
    final lost = r.type == ReportType.lost;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('قفل البلاغ', style: TextStyle(fontWeight: FontWeight.w800)),
        content: Text(
          lost
              ? 'لقيت حاجتك فعلًا؟ البلاغ هيتقفل وما هيظهرش للناس تاني.'
              : 'الحاجة اتسلّمت لصاحبها؟ البلاغ هيتقفل وما هيظهرش للناس تاني.',
          style: const TextStyle(height: 1.7),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('إلغاء', style: TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'أيوه، اقفل البلاغ',
              style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(reportServiceProvider).close(r.id);
      if (context.mounted) showSnack(context, 'تم قفل البلاغ');
    } catch (e) {
      if (context.mounted) showSnack(context, friendlyError(e));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(myReportsProvider);

    return SafeArea(
      child: async.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, _) => EmptyState(
          icon: Icons.cloud_off_outlined,
          title: 'مقدرناش نحمّل بلاغاتك',
          subtitle: friendlyError(e),
        ),
        data: (reports) {
          final active = reports.where((r) => !r.isClosed).length;
          final closed = reports.length - active;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              const Text(
                'بلاغاتي',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _StatCard(
                    value: AppUtils.arDigits(active),
                    label: 'بلاغ نشط',
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 12),
                  _StatCard(
                    value: AppUtils.arDigits(closed),
                    label: 'اتقفل بنجاح',
                    color: AppColors.text,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (reports.isEmpty)
                const EmptyState(
                  icon: Icons.description_outlined,
                  title: 'لسه ما نشرتش بلاغات',
                  subtitle: 'اضغط على (+) وانشر أول بلاغ ليك',
                )
              else
                for (final r in reports)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _MyReportCard(
                      report: r,
                      onOpen: () => openReport(context, r),
                      onClose: () => _confirmClose(context, ref, r),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label, required this.color});

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: kSoftShadow,
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: color),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MyReportCard extends StatelessWidget {
  const _MyReportCard({
    required this.report,
    required this.onOpen,
    required this.onClose,
  });

  final Report report;
  final VoidCallback onOpen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final lost = report.type == ReportType.lost;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: kSoftShadow,
      ),
      child: Column(
        children: [
          Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: onOpen,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    CategoryBox(type: report.type, category: report.category, size: 52),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            report.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              StatusChip.type(report.type),
                              const SizedBox(width: 6),
                              report.isClosed ? StatusChip.restored() : StatusChip.active(),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (!report.isClosed) ...[
            const Divider(height: 1, color: AppColors.border, indent: 14, endIndent: 14),
            InkWell(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
              onTap: onClose,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 13),
                alignment: Alignment.center,
                child: Text(
                  lost ? 'لقيت حاجتي، اقفل البلاغ' : 'اتسلّم، اقفل البلاغ',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.lost,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
