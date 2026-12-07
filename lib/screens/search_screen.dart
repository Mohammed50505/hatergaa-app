import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors.dart';
import '../core/theme.dart';
import '../core/utils.dart';
import '../models/report.dart';
import '../providers/providers.dart';
import '../services/search_history_service.dart';
import '../widgets/misc_widgets.dart';
import '../widgets/report_widgets.dart';
import 'report_details_screen.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  List<String> _history = [];
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final items = await SearchHistoryService.load();
    if (mounted) setState(() => _history = items);
  }

  Future<void> _saveQuery(String q) async {
    final items = await SearchHistoryService.add(q);
    if (mounted) setState(() => _history = items);
  }

  Future<void> _clearHistory() async {
    await SearchHistoryService.clear();
    if (mounted) setState(() => _history = []);
  }

  void _useHistory(String q) {
    _controller.text = q;
    _controller.selection = TextSelection.collapsed(offset: q.length);
    setState(() => _query = q);
  }

  List<Report> _filter(List<Report> all) {
    final q = AppUtils.normalizeArabic(_query);
    if (q.isEmpty) return const [];
    final words = q.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    return all.where((r) {
      if (r.isClosed) return false;
      final haystack = AppUtils.normalizeArabic(
        '${r.title} ${r.description} ${r.area} ${r.category.label}',
      );
      return words.every(haystack.contains);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final reportsAsync = ref.watch(allReportsProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const BackSquare(),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      height: 50,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: kSoftShadow,
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search_rounded, color: AppColors.primary, size: 22),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              autofocus: true,
                              textInputAction: TextInputAction.search,
                              onChanged: (v) => setState(() => _query = v),
                              onSubmitted: _saveQuery,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                              decoration: const InputDecoration(
                                hintText: 'دوّر على حاجة ضاعت منك...',
                                hintStyle: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textMuted,
                                  fontWeight: FontWeight.w600,
                                ),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                          if (_query.isNotEmpty)
                            GestureDetector(
                              onTap: () {
                                _controller.clear();
                                setState(() => _query = '');
                              },
                              child: const Icon(Icons.close_rounded,
                                  size: 20, color: AppColors.textMuted),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Expanded(
                child: _query.trim().isEmpty
                    ? _buildHistory()
                    : reportsAsync.when(
                        loading: () => const Center(
                          child: CircularProgressIndicator(color: AppColors.primary),
                        ),
                        error: (e, _) => EmptyState(
                          icon: Icons.cloud_off_outlined,
                          title: 'مقدرناش نحمّل البلاغات',
                          subtitle: friendlyError(e),
                        ),
                        data: _buildResults,
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistory() {
    if (_history.isEmpty) {
      return const SingleChildScrollView(
        child: EmptyState(
          icon: Icons.search_rounded,
          title: 'اكتب اللي بتدوّر عليه',
          subtitle: 'مثال: محفظة، مفتاح، موبايل سامسونج',
        ),
      );
    }
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'عمليات بحث سابقة',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _clearHistory,
                child: const Text(
                  'مسح',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final h in _history)
                GestureDetector(
                  onTap: () => _useHistory(h),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      h,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResults(List<Report> all) {
    final results = _filter(all);
    if (results.isEmpty) {
      return const SingleChildScrollView(
        child: EmptyState(
          icon: Icons.search_off_rounded,
          title: 'مفيش نتائج',
          subtitle: 'جرّب كلمة تانية، أو انشر بلاغ عن اللي بتدوّر عليه',
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: results.length + 1,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        if (i == 0) {
          return Text(
            'النتائج (${AppUtils.arDigits(results.length)})',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
          );
        }
        final r = results[i - 1];
        return ReportCard(
          report: r,
          onTap: () {
            _saveQuery(_query);
            openReport(context, r);
          },
        );
      },
    );
  }
}
