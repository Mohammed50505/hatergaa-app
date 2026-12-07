import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors.dart';
import '../core/theme.dart';
import '../core/utils.dart';
import '../models/report.dart';
import '../providers/providers.dart';
import '../widgets/misc_widgets.dart';
import '../widgets/report_widgets.dart';
import 'report_details_screen.dart';
import 'search_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  ReportType? _filter; // null = الكل
  bool _showAll = false;

  static const _previewCount = 10;

  List<Widget> _buildList(AsyncValue<List<Report>> async) {
    return async.when(
      loading: () => const [
        Padding(
          padding: EdgeInsets.only(top: 60),
          child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
        ),
      ],
      error: (e, _) => [
        EmptyState(
          icon: Icons.cloud_off_outlined,
          title: 'مقدرناش نحمّل البلاغات',
          subtitle: friendlyError(e),
        ),
      ],
      data: (all) {
        final active = all
            .where((r) => !r.isClosed && (_filter == null || r.type == _filter))
            .toList();
        if (active.isEmpty) {
          return const [
            EmptyState(
              icon: Icons.inbox_outlined,
              title: 'مفيش بلاغات لسه',
              subtitle: 'اضغط على (+) وانشر أول بلاغ',
            ),
          ];
        }
        final shown = _showAll ? active : active.take(_previewCount).toList();
        return [
          for (final r in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ReportCard(report: r, onTap: () => openReport(context, r)),
            ),
        ];
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).valueOrNull;
    final user = ref.watch(authStateProvider).valueOrNull;
    final name = profile?.name ?? user?.displayName ?? 'صديقي';
    final reportsAsync = ref.watch(allReportsProvider);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          // الهيدر
          Row(
            children: [
              Avatar(letter: AppUtils.initial(name)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppUtils.greeting(),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // البحث
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
            child: Container(
              height: 54,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: kSoftShadow,
              ),
              child: const Row(
                children: [
                  Icon(Icons.search_rounded, color: AppColors.textMuted, size: 22),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'دوّر على حاجة ضاعت منك...',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // التابات
          _SegmentTabs(
            value: _filter,
            onChanged: (v) => setState(() {
              _filter = v;
              _showAll = false;
            }),
          ),
          const SizedBox(height: 20),

          // عنوان القائمة
          Row(
            children: [
              const Text(
                'أحدث البلاغات',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => setState(() => _showAll = !_showAll),
                child: Text(
                  _showAll ? 'عرض أقل' : 'شوف الكل',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ..._buildList(reportsAsync),
        ],
      ),
    );
  }
}

class _SegmentTabs extends StatelessWidget {
  const _SegmentTabs({required this.value, required this.onChanged});

  final ReportType? value;
  final ValueChanged<ReportType?> onChanged;

  Widget _segment(String label, ReportType? type) {
    final selected = value == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            boxShadow: selected ? kSoftShadow : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: selected ? AppColors.text : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.segmentBg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          _segment('الكل', null),
          _segment('مفقود', ReportType.lost),
          _segment('موجود', ReportType.found),
        ],
      ),
    );
  }
}
